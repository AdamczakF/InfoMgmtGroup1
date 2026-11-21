Number 2:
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

____________________________________________________________________
Number 7:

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