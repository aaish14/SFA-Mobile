import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

const sections = [
  {
    "title": "Land records",
    "links": [
      {
        "label": "Land Acquisitions",
        "object": "Land_Acquisition__c"
      },
      {
        "label": "Projects",
        "object": "Project__c"
      },
      {
        "label": "Land Surveys",
        "object": "Land_Survey__c"
      },
      {
        "label": "Land Channel Partners",
        "object": "Land_Channel_Partner__c"
      },
      {
        "label": "Site Visits",
        "object": "Site_Visit__c"
      },
      {
        "label": "Land Payments",
        "object": "Land_Payment__c"
      }
    ]
  },
  {
    "title": "Documents and clearances",
    "links": [
      {
        "label": "Land Documents",
        "object": "Land_Document__c"
      },
      {
        "label": "Public Notices",
        "object": "Public_Notice__c"
      },
      {
        "label": "Land Objections",
        "object": "Land_Objection__c"
      },
      {
        "label": "Land Litigation Cases",
        "object": "Land_Litigation__c"
      },
      {
        "label": "Land NOCs",
        "object": "Land_NOC__c"
      },
      {
        "label": "Utility Connections",
        "object": "Utility_Connection__c"
      }
    ]
  },
  {
    "title": "People and activities",
    "links": [
      {
        "label": "Accounts",
        "object": "Account"
      },
      {
        "label": "Contacts",
        "object": "Contact"
      },
      {
        "label": "Tasks",
        "object": "Task"
      },
      {
        "label": "People",
        "object": "User"
      }
    ]
  },
  {
    "title": "Salesforce Files",
    "links": [
      {
        "label": "Files",
        "object": "ContentDocument"
      }
    ]
  }
];

export default class LandProjectWorkspace extends NavigationMixin(LightningElement) {
    sections = [];

    async connectedCallback() {
        this.sections = await Promise.all(sections.map(async section => ({
            title: section.title,
            links: await Promise.all(section.links.map(async link => ({
                label: link.label,
                url: await this[NavigationMixin.GenerateUrl]({
                    type: 'standard__objectPage',
                    attributes: { objectApiName: link.object, actionName: 'list' },
                    ...(link.object.endsWith('__c') ? { state: { filterName: 'All_Records' } } : {})
                })
            })))
        })));
    }
}