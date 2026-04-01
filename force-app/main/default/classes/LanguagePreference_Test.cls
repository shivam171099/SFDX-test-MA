@isTest
public class LanguagePreference_Test {
    @isTest
    private static void testUpdateLanguage(){
        test.startTest();
        LanguagePreference.updateLanguage('en_US');
        LanguagePreference.updateLanguage('NULL');
        test.stopTest();
    }
}