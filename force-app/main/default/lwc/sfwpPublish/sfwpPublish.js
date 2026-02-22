import { LightningElement, api, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { getFieldValue } from 'lightning/uiRecordApi';
import OPP_ID_FIELD from '@salesforce/schema/Opportunity.Id';
import OPP_SFWP_ID_FIELD from '@salesforce/schema/Opportunity.SFWP_Id__c';
import OPP_SFWP_LAST_PUB_DATETIME_FIELD from '@salesforce/schema/Opportunity.SFWP_Last_Published_DateTime__c';
// import OPP_SFWP_LAST_PUB_BY_FIELD from '@salesforce/schema/Opportunity.SFWP_Last_Published_By__c';
import publish from '@salesforce/apex/SfwpController.publish';
import getWPMeta from '@salesforce/apex/SfwpController.getWPMeta';

const LOG_TAG = "sfwpPublish.js";
const FIELDS = [
  OPP_ID_FIELD,
  OPP_SFWP_ID_FIELD,
  OPP_SFWP_LAST_PUB_DATETIME_FIELD,
  // OPP_SFWP_LAST_PUB_BY_FIELD
];

export default class SfwpPublish extends LightningElement {
  @api recordId;  
  @track isPublishing = false;
  @track record; 
  @track error;   //this holds errors 
  wpMeta;

  @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
  opportunity;

  @wire(getWPMeta, { oppId: '$recordId' })
  wpMetaResp({ error, data }) {
    if (data) {
      console.log(LOG_TAG, 'wpMetaResp: ', data);
      this.wpMeta = JSON.parse(data);
      switch(this.wpMeta.status) {
        case 'draft': this.wpMeta.statusLabel = 'Draft'; break;
        case 'publish': this.wpMeta.statusLabel = 'Published'; break;
        default: this.wpMeta.statusLabel = this.wpMeta.status; break;
      }
      this.error = undefined;
    } else if (error) {
      console.log(LOG_TAG, 'wpMeta:error ', error);
      this.error = JSON.stringify(error);
    }
  }
      

  get sfwpId() {
    return getFieldValue(this.opportunity.data, OPP_SFWP_ID_FIELD);
  }

  get lastPubDateTime() {
    return getFieldValue(this.opportunity.data, OPP_SFWP_LAST_PUB_DATETIME_FIELD);
  } 

  async handleDoPublish() {
    console.log(LOG_TAG, 'handleDoPublish: ', this.recordId);
    try {
      this.isPublishing = true;
      let res = await publish({oppId: this.recordId});
      console.log('publish res: ', res);
      if (typeof(res) === 'string') {
        res = JSON.parse(res);
      }
      this.isPublishing = false;
      if (!res.published) {
        this.error = JSON.stringify(res, null, 2);
      }
    } catch(e) {
      console.error('', e);
      this.error = e;
    };

  }

  async handleDoView() {
    console.log(LOG_TAG, 'handleDoView: ', this.sfwpId, this.wpMeta);
    if (this.sfwpId) {
      window.open(this.wpMeta.link, '_blank');
    }
  }

}