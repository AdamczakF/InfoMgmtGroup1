(:Number 3- Staff can query to find the value, type, Date of Creation, Artist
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

<Artworks>{
  for $a in doc("Artwork.xml")/Artworks/Artwork
  let $artist := doc("Artist.xml")/Artists/Artist[@ID = $a/@ArtistRef]
  where exists($artist)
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
      <TransactionRecord>{
        for $p in $a/Record/Private/Event/Purchase
        return local:transactionRecord($p/@TransactionRef)
      }</TransactionRecord>
    </Artwork>
} 
</Artworks>

(://Number 5- The artist should be able to query their own works with only the public record, private records are
// protected as they are considered to have sensitive information.:)

let $artistID := "ARTIST001"

return 
for $artist in doc("Artist.xml")/Artists/Artist[@ID = $artistID]
return
<ArtistDB ID="{$artist/@ID}">{
    $artist/Name,

    for $a in doc("Artwork.xml")/Artworks/Artwork
    where $a/ArtistRef = $artist/@ID
        and $a/Record/Public
    return
        <Artwork ID="{$a/@ID}" Type="{$a/@Type}">
            {$a/Name}
            {$a/DateOfCreation}
            <History>{
                for $e in $a/Record/Public/Event
                return <Event Type="{$e/@Type}"/>
            }
             </History>
        </Artwork>
}
</ArtistDB>
