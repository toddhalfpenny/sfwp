public with sharing class SfwpController {

    @AuraEnabled(cacheable=true)
    public static String getWPMeta(String oppId) {
        System.debug('getWPMeta: ' + oppId);
        Opportunity opp = [SELECT SFWP_Id__c FROM Opportunity WHERE Id = :oppId LIMIT 1];
        HttpRequest req = new HttpRequest();
        System.debug('opp.SFWP_Id__c: ' + oppId + ':' + opp.SFWP_Id__c);
        req.setEndpoint('callout:SFWPNamedCred/wp/v2/posts/' + opp.SFWP_Id__c);
        req.setMethod('GET');
        Http http = new Http();
        HTTPResponse res = http.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getBody());
        return res.getBody();
    }
    
    @AuraEnabled
    public static String publish(String oppId){
        System.debug('Publishing oppId' + oppId);
        Opportunity opp = [SELECT Company_Bio__c, Facebook__c, Instagram__c, Landing_Page__c, LinkedIn_Page__c, On_Website__c, SFWP_Id__c, Website__c FROM Opportunity WHERE Id = :oppId LIMIT 1];


        String instaString = getInstagramString(opp.Instagram__c);
        String linkedInString = getLinkedInString(opp.LinkedIn_Page__c);
        String landingPageString = getLandingPageString(opp.Landing_Page__c, opp.Website__c);

        String htmlString = '<div class="desc">' + parseString(opp.Company_Bio__c) + '</div><ul class="socials">' + instaString + linkedInString + landingPageString + '</ul>';
        String jsonBody = '{"content":"' + htmlString.replaceAll('"', '\\\\"') + '"}';
        System.debug(jsonBody);

        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:SFWPNamedCred/wp/v2/posts/' + opp.SFWP_Id__c);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(jsonBody);
        Http http = new Http();
        HTTPResponse res = http.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getBody());
        if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
            // Update the Opp
            opp.On_Website__c = true;
            opp.SFWP_Last_Published_By__c = UserInfo.getUserId();
            opp.SFWP_Last_Published_DateTime__c = System.now();
            opp.SFWP_Last_Published_Result__c = 'Success';
            Update opp;
             return '{"published": true}';
        } else {
            opp.SFWP_Last_Published_Result__c = res.getBody();
            Update opp;
            return res.getBody();
        }
    }

    private static String parseString(String str) {
        return '<p>' + str.replaceAll('\n', '</p><p>').replaceAll('\r', '') + '</p>';
    }
    
    private static String getInstagramString(String instagram) {
        if (instagram != null && instagram != '') {
            String[] urlParts = instagram.split('/');
            return '<li><a target="_blank" aria-label="view instagram" href="https://instagram.com/' + 
                urlParts[urlParts.size() - 1].replaceAll('@', '') +
                '" rel="noopener"><span class="dashicons dashicons-instagram"></span></a></li>';
        } else {
            return '';
        }
    }


     private static String getLinkedInString(String linkedInPage) {
        if (linkedInPage != null && linkedInPage != '') {
            String[] urlParts = linkedInPage.split('/');
            return '<li><a target="_blank" aria-label="view linkedin" href="https://www.linkedin.com/company/' + 
                urlParts[urlParts.size() - 1] +
                '" rel="noopener"><span class="dashicons dashicons-linkedin"></span></a></li>';
        } else {
            return '';
        }
    }

    private static String getLandingPageString(String landingPage, String website) {
        if (landingPage != null && landingPage != '') {
            String[] urlParts = landingPage.split('://');
            return '<li><a target="_blank" aria-label="view website" href="https://' + 
            urlParts[urlParts.size() - 1] +
                '" rel="noopener"><span class="dashicons dashicons-admin-site"></span></a></li>';
        } else if (website != null && website != '') {
            String[] urlParts = website.split('://');
            return '<li><a target="_blank" aria-label="view website" href="https://' + 
            urlParts[urlParts.size() - 1] +
                '" rel="noopener"><span class="dashicons dashicons-admin-site"></span></a></li>';
        } else {
            return '';
        }
    }
}