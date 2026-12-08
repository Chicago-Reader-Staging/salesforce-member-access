@IsTest
private class MemberCheckoutEventParserTest {
    static String body(String sessionJson) {
        return '{"id":"evt_1","type":"checkout.session.completed","data":{"object":' + sessionJson + '}}';
    }

    @IsTest static void parsesShippingAndName() {
        MemberCheckoutEventParser.Result r = MemberCheckoutEventParser.parseOne(body(
            '{"id":"cs_1","customer":"cus_1","customer_details":{"email":"  Jane.Doe@Example.COM ","name":"Jane Q  Doe","address":{"line1":"billing"}},'
            + '"collected_information":{"shipping_details":{"name":"Jane Doe","address":{"line1":"1 Main St","line2":"Apt 2","city":"Chicago","state":"IL","postal_code":"60601","country":"US"}}}}'));
        System.assert(r.isValid);
        System.assertEquals('evt_1', r.eventId);
        System.assertEquals('cs_1', r.sessionId);
        System.assertEquals('cus_1', r.customerId);
        System.assertEquals('jane.doe@example.com', r.email);
        System.assertEquals('Jane', r.firstName);
        System.assertEquals('Q Doe', r.lastName);
        System.assertEquals('1 Main St\nApt 2', r.street);
        System.assertEquals('US', r.country);
        System.assert(r.hasAddress);
    }

    @IsTest static void fallsBackToBillingAddressAndOneWordName() {
        MemberCheckoutEventParser.Result r = MemberCheckoutEventParser.parseOne(body(
            '{"id":"cs_2","customer_details":{"email":"cher@example.com","name":"Cher","address":{"line1":"9 Elm","city":"Evanston","country":"US"}}}'));
        System.assert(r.isValid);
        System.assertEquals(null, r.firstName);
        System.assertEquals('Cher', r.lastName);
        System.assertEquals('9 Elm', r.street);
        System.assertEquals(null, r.customerId);
    }

    @IsTest static void noAddressAndNoName() {
        MemberCheckoutEventParser.Result r = MemberCheckoutEventParser.parseOne(body('{"id":"cs_3","customer_details":{"email":"a@b.co"}}'));
        System.assert(r.isValid);
        System.assert(!r.hasAddress);
        System.assertEquals('a@b.co', r.lastName);
    }

    @IsTest static void rejectsMissingEmailBadJsonAndOtherTypes() {
        System.assert(!MemberCheckoutEventParser.parseOne(body('{"id":"cs_4","customer_details":{"name":"X Y"}}')).isValid);
        System.assert(!MemberCheckoutEventParser.parseOne('not json').isValid);
        System.assert(!MemberCheckoutEventParser.parseOne('').isValid);
        System.assert(!MemberCheckoutEventParser.parseOne('{"id":"evt","type":"invoice.paid","data":{"object":{}}}').isValid);
    }

    @IsTest static void parsesTwoHundredAtOnce() {
        List<MemberCheckoutEventParser.Request> reqs = new List<MemberCheckoutEventParser.Request>();
        for (Integer i = 0; i < 200; i++) {
            MemberCheckoutEventParser.Request q = new MemberCheckoutEventParser.Request();
            q.body = body('{"id":"cs_' + i + '","customer_details":{"email":"p' + i + '@example.com","name":"P ' + i + '"}}');
            reqs.add(q);
        }
        List<MemberCheckoutEventParser.Result> res = MemberCheckoutEventParser.parse(reqs);
        System.assertEquals(200, res.size());
        System.assertEquals('p199@example.com', res[199].email);
    }
}
