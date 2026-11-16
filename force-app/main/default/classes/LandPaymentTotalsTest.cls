@IsTest
private class LandPaymentTotalsTest {
    private static Land_Acquisition__c createLand(String name) {
        Land_Acquisition__c land = new Land_Acquisition__c(Name = name, Landowner_Email__c = 'sample@example.invalid');
        insert land;
        return land;
    }
    private static Decimal total(Id land) {
        return [SELECT Received_Amount__c FROM Land_Acquisition__c WHERE Id = :land].Received_Amount__c;
    }
    @IsTest static void paymentLifecycle() {
        Land_Acquisition__c first = createLand('Parcel A');
        Land_Acquisition__c second = createLand('Parcel B');
        Land_Payment__c approved = new Land_Payment__c(Name='Token', Land_Acquisition__c=first.Id, Status__c='Approved', Amount__c=125);
        Land_Payment__c pending = new Land_Payment__c(Name='Fees', Land_Acquisition__c=first.Id, Status__c='Requested', Amount__c=50);
        insert new List<Land_Payment__c>{approved, pending};
        Assert.areEqual(125, total(first.Id));
        pending.Status__c='Approved';
        update pending;
        Assert.areEqual(175, total(first.Id));
        approved.Land_Acquisition__c=second.Id;
        approved.Amount__c=150;
        update approved;
        Assert.areEqual(50, total(first.Id));
        Assert.areEqual(150, total(second.Id));
        pending.Status__c='Rejected';
        update pending;
        Assert.areEqual(0, total(first.Id));
        delete approved;
        Assert.areEqual(0, total(second.Id));
        undelete approved;
        Assert.areEqual(150, total(second.Id));
    }
    private static Land_Acquisition__c amounts(Id land) {
        return [SELECT Token_Advance_Amount__c, ATS_Amount__c, Sale_Deed_Amount__c, Brokerage_Amount__c FROM Land_Acquisition__c WHERE Id=:land];
    }
    @IsTest static void percentCalculations() {
        Land_Acquisition__c land = createLand('Terms');
        land.Total_Sale_Value__c=1000;
        land.Total_Registration_Value__c=800;
        land.Token_Advance_Percent__c=10;
        land.ATS_Percent__c=25;
        land.Sale_Deed_Percent__c=65;
        land.Brokerage_Percent__c=2;
        update land;
        Assert.isNull(amounts(land.Id).Token_Advance_Amount__c);
        land.Calculation_Basis__c='Total Sale Value';
        update land;
        Land_Acquisition__c result=amounts(land.Id);
        Assert.areEqual(100,result.Token_Advance_Amount__c);
        Assert.areEqual(250,result.ATS_Amount__c);
        Assert.areEqual(650,result.Sale_Deed_Amount__c);
        Assert.areEqual(20,result.Brokerage_Amount__c);
        land.Calculation_Basis__c='Total Registration Value';
        update land;
        result=amounts(land.Id);
        Assert.areEqual(80,result.Token_Advance_Amount__c);
        Assert.areEqual(200,result.ATS_Amount__c);
        Assert.areEqual(520,result.Sale_Deed_Amount__c);
        Assert.areEqual(16,result.Brokerage_Amount__c);
        land.Total_Registration_Value__c=null;
        update land;
        Assert.isNull(amounts(land.Id).Token_Advance_Amount__c);
    }
}