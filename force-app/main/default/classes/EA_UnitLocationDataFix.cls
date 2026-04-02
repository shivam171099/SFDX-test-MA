/*
------------------------------------------------------------------------------------------------------------------------------
* @NAME             :   EA_UnitLocationDataFix 
* @DESCRIPTION      :   class to create location records from unit addresses and associate location to unit
* @AUTHOR           :   Anshul Goel
* @DATE             :   25/10/2025(DD/MM/YYYY)
* MODIFICATION LOG:
* DEVELOPER                  DATE                        DESCRIPTION
* Anshul Goel                25/10/2025                  
* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
*/
public class EA_UnitLocationDataFix {

    //  State code to full name mapping
  /*  private static final Map<String, String> STATE_MAP = new Map<String, String>{
        'AL' => 'Alabama', 'AK' => 'Alaska', 'AZ' => 'Arizona', 'AR' => 'Arkansas',
        'CA' => 'California', 'CO' => 'Colorado', 'CT' => 'Connecticut', 'DE' => 'Delaware',
        'FL' => 'Florida', 'GA' => 'Georgia', 'HI' => 'Hawaii', 'ID' => 'Idaho',
        'IL' => 'Illinois', 'IN' => 'Indiana', 'IA' => 'Iowa', 'KS' => 'Kansas',
        'KY' => 'Kentucky', 'LA' => 'Louisiana', 'ME' => 'Maine', 'MD' => 'Maryland',
        'MA' => 'Massachusetts', 'MI' => 'Michigan', 'MN' => 'Minnesota', 'MS' => 'Mississippi',
        'MO' => 'Missouri', 'MT' => 'Montana', 'NE' => 'Nebraska', 'NV' => 'Nevada',
        'NH' => 'New Hampshire', 'NJ' => 'New Jersey', 'NM' => 'New Mexico', 'NY' => 'New York',
        'NC' => 'North Carolina', 'ND' => 'North Dakota', 'OH' => 'Ohio', 'OK' => 'Oklahoma',
        'OR' => 'Oregon', 'PA' => 'Pennsylvania', 'RI' => 'Rhode Island', 'SC' => 'South Carolina',
        'SD' => 'South Dakota', 'TN' => 'Tennessee', 'TX' => 'Texas', 'UT' => 'Utah',
        'VT' => 'Vermont', 'VA' => 'Virginia', 'WA' => 'Washington', 'WV' => 'West Virginia',
        'WI' => 'Wisconsin', 'WY' => 'Wyoming', 'DC' => 'District of Columbia',
        'AB' => 'Alberta', 'BC' => 'British Columbia', 'MB' => 'Manitoba', 'NB' => 'New Brunswick',
        'NL' => 'Newfoundland and Labrador', 'NS' => 'Nova Scotia', 'ON' => 'Ontario', 'PE' => 'Prince Edward Island',
        'QC' => 'Quebec', 'SK' => 'Saskatchewan', 'NT' => 'Northwest Territories', 'NU' => 'Nunavut',
        'YT' => 'Yukon'
    };*/
    

    // Country code to full name mapping
    private static final Map<String, String> COUNTRY_MAP = new Map<String, String>{
        'US' => 'United States', 'CA' => 'Canada', 'MX' => 'Mexico', 'GB' => 'United Kingdom',
        'FR' => 'France', 'DE' => 'Germany', 'IT' => 'Italy', 'ES' => 'Spain',
        'AU' => 'Australia', 'JP' => 'Japan', 'CN' => 'China', 'IN' => 'India',
        'BR' => 'Brazil', 'AR' => 'Argentina', 'RU' => 'Russia', 'ZA' => 'South Africa'
    };
    // This method is executing the main logic.
    public static void processUnitAddresses() {
        // Query all Units with address information but no Location lookup
        List<Unit__c> units = [
            SELECT Id, Name, EA_Address__Street__s, EA_Address__City__s, 
                   EA_Address__StateCode__s, EA_Address__CountryCode__s, 
                   EA_Address__PostalCode__s, Location__c,EA_Address__Longitude__s,EA_Address__Latitude__s
            FROM Unit__c  WHERE EA_Address__Street__s != NULL  AND EA_Address__City__s != NULL AND EA_Address__StateCode__s != NULL WITH SECURITY_ENFORCED LIMIT 10000
        ];
                
        // Map to store unique address combinations and locations to create
        Map<String, Schema.Location> addressToLocationMap = new Map<String, Schema.Location>();
        List<Unit__c> unitsToUpdate = new List<Unit__c>();
        List<Schema.Location> LocationList = new List<Schema.Location>();
        
        // Process each unit and create unique locations
        for (Unit__c unit : units) {
            String addressKey = (unit.EA_Address__Street__s + '|' + 
                               unit.EA_Address__City__s + '|' + 
                               unit.EA_Address__StateCode__s).toLowerCase();
            
            if (!addressToLocationMap.containsKey(addressKey)) {
                Schema.Location lcton = new Schema.Location();
                lcton.Name = unit.EA_Address__Street__s;
                lcton.EA_Street_PO_Box__c = unit.EA_Address__Street__s;
                lcton.EA_City__c = unit.EA_Address__City__s;
                //lcton.EA_State__c = STATE_MAP.get(unit.EA_Address__StateCode__s);
                lcton.EA_State__c = unit.EA_Address__StateCode__s;
                lcton.EA_Country__c = COUNTRY_MAP.get(unit.EA_Address__CountryCode__s);
                lcton.EA_Zip_Code__c = unit.EA_Address__PostalCode__s;
                lcton.Longitude = unit.EA_Address__Longitude__s;
                lcton.Latitude = unit.EA_Address__Latitude__s;
                addressToLocationMap.put(addressKey, lcton);
                LocationList.add(lcton);
            }
        }
        
        // Insert unique locations
        if (!LocationList.isEmpty() && Schema.sObjectType.Location.isCreateable()) {
            Insert LocationList;
        }
        
        // Update units with location references
        for (Unit__c unit : units) {
            String addressKey = (unit.EA_Address__Street__s + '|' + 
                               unit.EA_Address__City__s + '|' + 
                               unit.EA_Address__StateCode__s).toLowerCase();
            
            Schema.Location location = addressToLocationMap.get(addressKey);
            if (location != null) {
                unit.Location__c = location.Id;
                unitsToUpdate.add(unit);
            }
        }
        
        // Update units
        if (!unitsToUpdate.isEmpty() && Schema.sObjectType.Unit__c.isUpdateable()) {
            update unitsToUpdate;
        }
    }
}