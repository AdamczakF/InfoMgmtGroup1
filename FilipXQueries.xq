// Number 1 includes a private/public system. It only displays bookings if the request is internal
// i.e. staff accessing bookings. The variables can be changed for different scenatios

(: Number 1 (Version 2) - Is the venue free on the given date? :)
declare function local:is-available($venue, $y, $m, $d) as xs:boolean {
    empty($venue/UnavailableTimes/UnavailableTime/DateTime/Date
        [Year = $y and Month = $m and Day = $d])
};

let $y := "2026"
let $m := "11"
let $d := "03"
let $internal := false()

return
<Availability>{
    for $v in doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/EventVenues.xml")//EventVenue
    return
    if (local:is-available($v, $y, $m, $d))
    then
        <Available RoomID="{$v/@ID}">
            {$v/RoomName}
            {$v/Capacity}
            {$v/VenuePrice}
        </Available>
    else
        if ($internal)
        then
        for $b in doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Bookings.xml")//Booking
        where $b/@ID = $v//UnavailableTime/@BookingRef and $b/DateTime/Date[Year = $y and Month = $m and Day = $d]
        return
            <Unavailable RoomID="{$v/@ID}">
                {$b}
            </Unavailable>
        else
            <Unavailable RoomID="{$v/@ID}"/>
}</Availability>


// Number 5 fetches the current security system status and fetches staff details

(: Number 6 - What is the security system status? :)
let $sys     := doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/SecuritySystem.xml")/SecuritySystem
let $sensors := $sys/SensorStatus
let $staff := doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Staff.xml")/StaffMembers/Staff

return
<CurrentStatus systemStatus="{$sys/@SystemStatus}" emergency="{$sys/@SystemStatus = 'Emergency'}">
    {$sensors/Temperature}
    {$sensors/Humidity}
    {$sensors/AirQuality}
    <ActiveEvents>
        <Count>{count($sys/SecurityEvents/SecurityEvent)}</Count>
        {for $e in $sys/SecurityEvents/SecurityEvent
        return
            <SecurityEvent ID = "{$e/@ID}" Classification = "{$e/@Classification}">
                {$e/Description}
                <StaffAssigned>
                {for $s in $staff where $s/@ID = $e/StaffAssigned/StaffRef 
                return
                    <Staff ID = "{$s/@ID}" Type = "{$s/@Type}">
                    {$s/Name}
                    </Staff>}
                </StaffAssigned> 
            </SecurityEvent> }
    </ActiveEvents>
    <StaffOnDuty>
        {for $s in $staff where $s/@ID = $sys/SecurityStaffOnDuty/StaffRef 
        return
            <Staff ID = "{$s/@ID}" Type = "{$s/@Type}">
                {$s/Name}
            </Staff> }
    </StaffOnDuty>
</CurrentStatus>
