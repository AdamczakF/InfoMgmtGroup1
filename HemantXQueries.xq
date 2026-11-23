(:Number 3- Staff can query to find the value, type, Date of Creation, Artist
//and record of the artworks.:)

(://Finds the matching transaction ID belong to a transaction in an artworks record:)
declare function local:transactionRecord($ref) as element()? {
  let $t := doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Transaction.xml")/Transactions/Transaction[@ID = $ref]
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
  
  for $a in doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Artwork.xml")/Artworks/Artwork
  let $artist := doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Artist.xml")/Artists/Artist[@ID = $a/@ArtistRef]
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

(://Number 5- The artist should be able to query their own works with only the public record, private records are
// protected as they are considered to have sensitive information.:)

let $artistID := "ARTIST001"
let $internal := true()
let $staff := doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Staff.xml")/StaffMembers/Staff


for $artist in doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Artist.xml")/Artists/Artist[@ID = $artistID]
return
<Artist ID="{$artist/@ID}">
{
  $artist/Name,

  for $artwork in doc("/Users/filipadamczak/TCD Coursework/TCD Notes/InfoMgmtGroup1/Artwork.xml")/Artworks/Artwork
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