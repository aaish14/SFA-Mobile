trigger LandPaymentTotalsTrigger on Land_Payment__c (after insert, after update, after delete, after undelete) {
    Set<Id> landIds = new Set<Id>();
    if (Trigger.old != null) {
        for (Land_Payment__c payment : Trigger.old) {
            if (payment.Status__c == 'Approved') {
                landIds.add(payment.Land_Acquisition__c);
            }
        }
    }
    if (Trigger.new != null) {
        for (Land_Payment__c payment : Trigger.new) {
            if (payment.Status__c == 'Approved') {
                landIds.add(payment.Land_Acquisition__c);
            }
        }
    }
    LandPaymentTotals.refresh(landIds);
}