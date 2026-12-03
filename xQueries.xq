(: ===== Number 1: BookEventSpace ===== :)
(: is-available function. Decides whether a venue is available at a certain date and time :)
declare function local:is-available($venue, $y, $m, $d) as xs:boolean {
    empty($venue/UnavailableTimes/UnavailableTime/DateTime/Date
        [Year = $y and Month = $m and Day = $d])
};

(: Query Parameters :)
let $y := "2026"
let $m := "11"
let $d := "03"
(: Attribute assigned by system indicating whether the caller is internal (staff) or not :)
let $internal := false()

return
(: List of all venues, split by availability :)
<Availability>{
    for $v in doc("EventVenues.xml")//EventVenue
    return
    if (local:is-available($v, $y, $m, $d))
    then
        (: List of venues available and the queried date and time :)
        <Available RoomID="{$v/@ID}">
            {$v/RoomName}
            {$v/Capacity}
            {$v/VenuePrice}
        </Available>
    else
        (: if caller is staff, find the booking associated with the unavailable venue :)
        if ($internal)
        then
        for $b in doc("Bookings.xml")//Booking
        where $b/@ID = $v//UnavailableTime/@BookingRef and $b/DateTime/Date[Year = $y and Month = $m and Day = $d]
        (: List of unavailable venues with booking details (staff caller) :)
        return
            <Unavailable RoomID="{$v/@ID}">
                {$b}
            </Unavailable>
        else
            (: List of unavailable venues without booking details (non-staff caller) :)
            <Unavailable RoomID="{$v/@ID}"/>
}</Availability>

(: ===== Number 2: SecuritySystemStatus ===== :)
(: Declare local variables :)
let $sys := doc("SecuritySystem.xml")/SecuritySystem
let $sensors := $sys/SensorStatus
let $staff := doc("Staff.xml")/StaffMembers/Staff

return
<CurrentStatus systemStatus="{$sys/@SystemStatus}" emergency="{$sys/@SystemStatus = 'Emergency'}">
    {(: Sensor information :)}
    {$sensors/Temperature}
    {$sensors/Humidity}
    {$sensors/AirQuality}
    <ActiveEvents>
        <Count>{count($sys/SecurityEvents/SecurityEvent)}</Count>
        {for $e in $sys/SecurityEvents/SecurityEvent
        return
            (: List of active security events :)
            <SecurityEvent ID = "{$e/@ID}" Classification = "{$e/@Classification}">
                {$e/Description}
                <StaffAssigned>
                {(: Retrieve staff from Staff.xml by matching standard reference :)}
                {for $s in $staff where $s/@ID = $e/StaffAssigned/StaffRef
                return
                    <Staff ID = "{$s/@ID}" Type = "{$s/@Type}">
                    {$s/Name}
                    </Staff>}
                </StaffAssigned>
            </SecurityEvent> }
    </ActiveEvents>
    <StaffOnDuty>
        {(: Retrieve staff from Staff.xml by matching standard reference :)}
        {for $s in $staff where $s/@ID = $sys/SecurityStaffOnDuty/StaffRef
        return
            <Staff ID = "{$s/@ID}" Type = "{$s/@Type}">
                {$s/Name}
            </Staff> }
    </StaffOnDuty>
</CurrentStatus>

(: ===== Number 3: ProfitLossStatement ===== :)
declare option output:indent "yes";
declare function local:total($type)
{
    xs:decimal(
        sum(
            doc("Transaction.xml")/Transactions/Transaction[@Type = $type]/Amount
        )
    )
};

let $income := local:total("Income"),
    $expenses := local:total("Expense")
return
    <ProfitLossStatement>
        <IncomeReceived>
        {
            for $t in doc("Transaction.xml")/Transactions/Transaction,
                $e in doc("Entity.xml")/Entities/Entity
            where $e/@ID = $t/Income/@EntityRef
            return
                <Income>
                    {$t/@ID}
                    {$e/Name}
                    {$t/Amount}
                </Income>
        }
        </IncomeReceived>
        <ExpensesPaid>
        {
            for $t in doc("Transaction.xml")/Transactions/Transaction
            where $t/@Type = "Expense"
            return
                <Expense>
                    {$t/@ID}
                    {$t/Expense/Name}
                    {$t/Amount}
                </Expense>
        }
        </ExpensesPaid>
        <TotalIncome>{$income}</TotalIncome>
        <TotalExpenses>{$expenses}</TotalExpenses>
        <NetSurplusDeficit>{$income - $expenses}</NetSurplusDeficit>
    </ProfitLossStatement>

(: ===== Number 4: GetEventDetails ===== :)
declare function local:TodayEvents($day as xs:integer, $month as xs:integer,$year as xs:integer){
   for $e in doc("Bookings.xml")/Bookings/Booking
   where xs:integer($e/DateTime/Date/Day) eq $day
   and xs:integer($e/DateTime/Date/Month) eq $month
   and xs:integer($e/DateTime/Date/Year) eq $year
   return
   if ($e/EventBooking) then
     <Event>
       {$e/@ID}
       {$e/@Type}
       {$e/@EntityRef}

       {$e/DateTime}
       {$e/NumberOfAttendees}
       <Venue>
       {$e/EventBooking/@VenueRef}
       {$e/EventBooking/@CourseRef}
       {$e/EventBooking/Duration}
       </Venue>



      <Staff>
            {
              for $s in $e/EventBooking/StaffAssigned/StaffRef
              return <StaffRef>{ string($s) }</StaffRef>
            }
      </Staff>
     </Event>
  else
   <Event>
       {$e/@ID}
       {$e/@Type}
       {$e/@EntityRef}
       {$e/Tour/@StaffRef}
       {$e/DateTime}
       {$e/NumberOfAttendees}
     </Event>
};
for $i in local:TodayEvents(4,12,2026)/Venue,
    $d in doc("EventVenues.xml")/EventVenues/EventVenue,
      $c in doc("OfflineCourse.xml")/OfflineCourses/OfflineCourse
where $d/@ID = $i/@VenueRef and $c/@ID = $i/@CourseRef
return
  <Venue>
    {$d/@ID}
    {$d/RoomName}
    {$d/Capacity}
    {$c/Name}
  </Venue>

(: ===== Number 5: GetPublicArtworkDetails ===== :)
declare function local:returnPublicData($name){
  for $d in doc("Artwork.xml")/Artworks/Artwork
  let $p:=$d/Record/Public
  where contains($d/Name, $name)
  return
  <Data>
      {$d/Name}
      {$d/Description}
      {$d/Value}
      {$d/DateOfCreation}
      {$p}
  </Data>
};

local:returnPublicData("Still Life")

(: ===== Number 6: SearchArtworks ===== :)
(:Search Artworks- Staff can query to find the value, type, Date of Creation, Artist
//and record of the artworks.:)
(://Finds the matching transaction ID belong to a transaction in an artworks record:)
declare function local:transactionRecord($ref) as element()? {
  let $t := doc("Transaction.xml")/Transactions/Transaction[@ID = $ref]
    where exists($t) and $t/@Type = "Expense"

    return
      <Transaction Amount="{$t/Amount}" MethodOfPayment="{$t/MethodOfPayment}" >
        {$ref}
        {$t/Expense/Reason}
      </Transaction>
};

<Artworks>
{
  let $searchID := "null"

  for $a in doc("Artwork.xml")/Artworks/Artwork
  let $artist := doc("Artist.xml")/Artists/Artist[@ID = $a/@ArtistRef]
  where exists($artist) and ($searchID = $a/@ID or $searchID = "null")
  return
    <Artwork ID="{$a/@ID}" Type="{$a/@Type}">
      {$a/Name}
      {$a/Value}
      {$a/DateOfCreation}
      <Artist ID="{$artist/@ID}">
        {$artist/Name}
        {$artist/Nationality}
        {$artist/Commission}
      </Artist>
        <TransactionRecord>
        {
          for $p in $a/Record/Private/Event/Purchase
          return local:transactionRecord($p/@TransactionRef)
        }
        </TransactionRecord>
      </Artwork>
}
</Artworks>

(: ===== Number 7: GetArtistCatalogue ===== :)
(://ReviewArtistCatalogue- The artist should be able to query their own works with only the public record, private records are
// protected as they are considered to have sensitive information.:)
let $artistID := "ARTIST001"
let $internal := true()
let $staff := doc("Staff.xml")/StaffMembers/Staff

for $artist in doc("Artist.xml")/Artists/Artist[@ID = $artistID]
return
<Artist ID="{$artist/@ID}">
{
  $artist/Name,

  for $artwork in doc("Artwork.xml")/Artworks/Artwork
  where $artwork/@ArtistRef = $artist/@ID
  return
    <Artwork ID="{$artwork/@ID}" Type="{$artwork/@Type}">
      {$artwork/Name}
      {$artwork/DateOfCreation}
      <History>
        {if($internal)
        then
          for $event in $artwork/Record/Private/Event
          return
            <Event Type="{$event/@Type}">
            </Event>
        }
        {for $event in $artwork/Record/Public/Event
          return
            <Event Type="{$event/@Type}">
              {if($internal)
              then
                <StaffAssigned>
                  {for $s in $staff where $s/@ID = $event//StaffRef
                  return
                    <Staff ID = "{$s/@ID}" Type = "{$s/@Type}">
                      {$s/Name}
                    </Staff>
                  }
                </StaffAssigned>
              }
            </Event>
        }
      </History>
    </Artwork>
}
</Artist>

(: ===== Number 8: GetCourseDetails ===== :)
(: Staff Query - Retrieve existing educational courses and their details :)
let $courses := doc("OfflineCourse.xml")/OfflineCourses/OfflineCourse
let $venues := doc("EventVenues.xml")/EventVenues/EventVenue
let $entities := doc("Entity.xml")/Entities/Entity
let $bookings := doc("Bookings.xml")/Bookings/Booking
let $staff := doc("Staff.xml")/StaffMembers/Staff

return
<EducationalCourses>
{
  for $c in $courses
  return
    <Course ID="{$c/@ID}">
    <CourseName>{data($c/Name)}</CourseName>
    <CourseCost>{data($c/Cost)}</CourseCost>
      {$c/HasExam}
      {$c/Credits}
      <VenueDetails>
      {
        for $v in $venues
        where $v/@ID = $c/@VenueRef
        return
          <Venue ID="{$v/@ID}">
            {$v/RoomName}
            {$v/Capacity}
            {$v/VenuePrice}
          </Venue>
      }
      </VenueDetails>
      <Attendees>
      {
        for $e in $entities
        where $e/@ID = $c/Enrolled/EntityRef
        return
          <Attendee ID="{$e/@ID}" Type="{$e/@Type}">
            {$e/Name}
            {$e/Email}
          </Attendee>
      }
      </Attendees>
      <VenueBookings>
      {
        for $b in $bookings
        where $b/EventBooking/@CourseRef = $c/@ID
        return
          <VenueBooking ID="{$b/@ID}">
            {$b/DateTime}
            {$b/NumberOfAttendees}
            <StaffAssigned>
            {
              for $s in $staff
              where $s/@ID = $b/EventBooking/StaffAssigned/StaffRef
              return
                <Staff ID="{$s/@ID}" Type="{$s/@Type}">
                  {$s/Name}
                </Staff>
            }
            </StaffAssigned>
          </VenueBooking>
      }
      </VenueBookings>
    </Course>
}
</EducationalCourses>
