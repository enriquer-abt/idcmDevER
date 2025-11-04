@isTest
private class NewLineTest {
    @isTest
    private static void testNewLine(){
        NewLine nl = new NewLine();
       System.assertEquals( '\r\n', nl.NewLine); 
    }
}