public class Q2CWrapper {
        public Account acc;
        public Quote_to_Contract__c Q2C;
    	public Contact con;
    	public String str;
        
        public Q2CWrapper(Account acc, Quote_to_Contract__c Q2C, Contact con,String name) {
            this.acc = acc;
            this.Q2C = Q2C;
            this.con = con;
            this.str = name;
            System.debug('Acc: ' + acc + 'Con: ' + con + 'Q2C: ' + Q2C + 'Name: ' + name);
        }
    }