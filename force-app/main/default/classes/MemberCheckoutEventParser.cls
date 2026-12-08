/**
 * Reads a Stripe checkout.session.completed event body, as the Stripe app for Salesforce Platform
 * stores it in stripeGC__Stripe_Event__c.stripeGC__Request_Body__c, and returns the fields the
 * Flow Member: Checkout Completed Contact Upsert needs. Flow cannot parse JSON, so this class does
 * only that: parse and normalize. The Flow does the matching and the writes.
 *
 * Address: the shipping address when Checkout collected one (collected_information.shipping_details,
 * or shipping_details on older API versions), else customer_details.address.
 * Name: customer_details.name, else the shipping name. The last word is the last name and the rest
 * is the first name; a one-word name is the last name only, since Contact requires a last name.
 * Email is trimmed and lower-cased.
 */
public with sharing class MemberCheckoutEventParser {
    public class Request {
        @InvocableVariable(label='Request Body' required=true)
        public String body;
    }

    public class Result {
        @InvocableVariable public Boolean isValid = false;
        @InvocableVariable public String error;
        @InvocableVariable public String eventId;
        @InvocableVariable public String sessionId;
        @InvocableVariable public String customerId;
        @InvocableVariable public String email;
        @InvocableVariable public String fullName;
        @InvocableVariable public String firstName;
        @InvocableVariable public String lastName;
        @InvocableVariable public String street;
        @InvocableVariable public String city;
        @InvocableVariable public String state;
        @InvocableVariable public String postalCode;
        @InvocableVariable public String country;
        @InvocableVariable public Boolean hasAddress = false;
    }

    @InvocableMethod(label='Parse Stripe Checkout Event' description='Reads name, email, Customer ID and address from a checkout.session.completed event body.')
    public static List<Result> parse(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request req : requests) {
            results.add(parseOne(req == null ? null : req.body));
        }
        return results;
    }

    public static Result parseOne(String body) {
        Result r = new Result();
        if (String.isBlank(body)) {
            r.error = 'The event body is empty.';
            return r;
        }
        Map<String, Object> event;
        try {
            event = (Map<String, Object>) JSON.deserializeUntyped(body);
        } catch (Exception e) {
            r.error = 'The event body is not valid JSON.';
            return r;
        }
        r.eventId = str(event.get('id'));
        if (str(event.get('type')) != 'checkout.session.completed') {
            r.error = 'Not a checkout.session.completed event.';
            return r;
        }
        Map<String, Object> session = asMap(asMap(event.get('data')).get('object'));
        r.sessionId = str(session.get('id'));
        r.customerId = str(session.get('customer'));

        Map<String, Object> details = asMap(session.get('customer_details'));
        String email = str(details.get('email'));
        if (email == null) {
            email = str(session.get('customer_email'));
        }
        r.email = email == null ? null : email.trim().toLowerCase();

        Map<String, Object> shipping = asMap(asMap(session.get('collected_information')).get('shipping_details'));
        if (shipping.isEmpty()) {
            shipping = asMap(session.get('shipping_details'));
        }
        Map<String, Object> address = asMap(shipping.get('address'));
        if (address.isEmpty()) {
            address = asMap(details.get('address'));
        }

        String name = str(details.get('name'));
        if (name == null) {
            name = str(shipping.get('name'));
        }
        r.fullName = name;
        if (name != null) {
            // Same split as the site's Accounts::split_name(): the first word is the first name,
            // the rest the last name, so a two-part last name stays whole. One word is the last
            // name here, because Salesforce requires LastName.
            String clean = name.normalizeSpace();
            Integer space = clean.indexOf(' ');
            r.firstName = space < 0 ? null : clean.substring(0, space);
            r.lastName = space < 0 ? clean : clean.substring(space + 1);
        }

        String line1 = str(address.get('line1'));
        String line2 = str(address.get('line2'));
        r.street = line1 == null ? line2 : (line2 == null ? line1 : line1 + '\n' + line2);
        r.city = str(address.get('city'));
        r.state = str(address.get('state'));
        r.postalCode = str(address.get('postal_code'));
        r.country = str(address.get('country'));
        r.hasAddress = r.street != null || r.city != null || r.postalCode != null;

        if (r.email == null) {
            r.error = 'The Checkout Session has no customer email, so no Contact can be matched or created safely.';
            return r;
        }
        if (r.lastName == null) {
            r.lastName = r.email;
        }
        r.isValid = true;
        return r;
    }

    private static Map<String, Object> asMap(Object o) {
        return o instanceof Map<String, Object> ? (Map<String, Object>) o : new Map<String, Object>();
    }

    private static String str(Object o) {
        if (o == null) {
            return null;
        }
        String s = String.valueOf(o).trim();
        return s.length() == 0 ? null : s;
    }
}
