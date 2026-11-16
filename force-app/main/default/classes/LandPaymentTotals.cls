public without sharing class LandPaymentTotals {
    public static void refresh(Set<Id> landIds) {
        if (landIds.isEmpty()) {
            return;
        }
        // Lock parents before reading payments so concurrent updates cannot persist an older sum.
        List<Land_Acquisition__c> parents = [
            SELECT Id, Received_Amount__c FROM Land_Acquisition__c WHERE Id IN :landIds FOR UPDATE
        ];
        Map<Id, Decimal> totals = new Map<Id, Decimal>();
        for (AggregateResult result : [
            SELECT Land_Acquisition__c land, SUM(Amount__c) total
            FROM Land_Payment__c
            WHERE Land_Acquisition__c IN :landIds AND Status__c = 'Approved'
            GROUP BY Land_Acquisition__c
        ]) {
            totals.put((Id)result.get('land'), (Decimal)result.get('total'));
        }
        List<Land_Acquisition__c> updates = new List<Land_Acquisition__c>();
        for (Land_Acquisition__c land : parents) {
            Decimal total = totals.get(land.Id) ?? 0;
            if (land.Received_Amount__c != total) {
                updates.add(new Land_Acquisition__c(Id = land.Id, Received_Amount__c = total));
            }
        }
        if (!updates.isEmpty()) {
            update updates;
        }
    }
}