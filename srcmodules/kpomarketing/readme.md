# KPOMARKETING

## WfAttrUtils
Object create to get all attributes (from workflow, all forms, all category) in one struct.

Contains two main methods:
 - GetListAllAttributes(WorkID,	SubWorkID, TaskID): get all attributes as List [Assoc]. Every List Item has property 'Key', 'Value' and 'IsDate'. If value type - date, IsDate = true

 - GetAssocAllAttributes(WorkID,	SubWorkID, TaskID): get all attributes as Assoc. Every key Assoc - key, value - value.

*KEY FORMULA*

- *Category attributes*

 1. simple attribute - 'CAT.category display name.attribute display name'
 2. attribute from one-line set attribute - 'CAT.category display name.set_name.attribute display name'
 3. attribute from multiline set attribute - 'CAT.category display name.set_name.Index.attribute display name'

 - *Form Attributes*
 
 4. simple attribute - FORM.form name.attribute display name
 5. attribute from one-line set attribute - FORM.form name.set_name.attribute display name
 6. attribute from multiline set attribute - FORM.form name.set_name.Index.attribute display name

 - *Workflow Attributes*

7. If attribute has one value - WF.attribute display name
8. If attribute has more than one value - WF.attribute display name.Index  

**IMPORTANT: if any simple attribute from form/set/category (p 1-6) has more one value, than to every key will be added".Index"**

 - *Special attributes*:

9. WF.TaskTitle 
10. WF.DueDate (max value from SubWorkTask_DateDue_Min, SubWorkTask_DateDue_Max)
11. TaskLinkSmartUI (lint to task in smart UI)
12. TaskLink (link to task in classic)

## **Event scripts:**

### **KPO: Marketing: Send Assign Notification**

*Condition*: Workflow has attribute "AssignNotificationTemplateId", where value is template id from data base table "SSEmailTemplates". 

*Description*: Find notification template, tagging message body and subject (use 
WfAttrUtils.GetListAllAttributes() to get tag value). Send email notification to performers.

*ATTENTION: if wf step has't performers, event script return error: "Performers not found."*

### **KPO: Marketing: Set performers**

*Condition*: Workflow has attributes:
 1. Attribute selected performer. User select value (this value will be used for attribute performer, p.2)
  Type 'Text: Table Key Lookup' and name 'any prefix **Performer**', where possible values as **"user.LastName user.FirstName (user.Login)'".** For example: "Select MBS Manager Performer", "Next Performer".
 2. Attribute performer. Script set value by value from attribute selected performer (p.1)
 Type 'User: Field' and name is attribute from p.1 + "_User". For example:  MBS Manager Performer_User: "Select MBS Manager Performer_User", "Next Performer_User"

*Description*: Find name pair attributes: source field (p.1) and updated field (p.2). Then, for every pair:
1. get source attribute value (p.1),
2. get selected user
3. set updated attribute value (p.2) by found user.


### **KPO: Marketing: Send notification**

*Condition*: Workflow has attributes:
 1. NotificationTemplateId - Notification template id from data base table "SSEmailTemplates". 
 2. NotificationRecipientGroup - User group attribute.  One or some group, which is recipients notification.
 3. NotificationSourceFolderAttaches (Optional) - Folder name. This folder must be into workflow "Attachments". All files of this folder will be attach to notification.

*Description*: Find notification template (attribute p.1), tagging message body and subject (use 
WfAttrUtils.GetListAllAttributes() to get tag value).  Send email notification with attachments from folder (attribute p.3, if this attribute was setted) to recipients (attribute p.2).

### **KPO: Marketing: Update wf attachment folders world permissions**

*Description*: Set pWORLDPERM for every folder in "Attachments" value such as pWORLDPERM from workflow "Attachments"

### **KPO: Marketing: Create invoice compound for fin**

*Description*: Create compound named as workspace (Initiation Item). Compound will be contains  copy node attachment from Initiation Item folder "Memo" (with extention ".pdf"). This copy node is Invoice.
Created compound will has classification:
 - Finance (AKS_FIN) : Finance Compound Invoice
 - workspace classification, cross-reference to workspace and category "Finance Invoice". 
 
 Also category attributes (category "Finance Invoice") will be setted: 
 - Priority(value from attribute workflow), 
 - Is Invoice (=false),
 - UD performer. 
 - Department Code

Copied invoice attachment will has classification: 
 - Finance (AKS_FIN) : Finance Compound :Invoice
 - Finance (AKS_FIN) : Finance Invoice
 - workspace classification. 

 Also category attributes (category "Finance Invoice") will be setted: 
 - Priority(value from attribute workflow), 
 - Is Invoice (=true),
 - UD performer,
 - Department Code 

### **KPO: Marketing: Set initiated workflow**

*Description*: add info about workflow to InitiationItem.pExtendedData (key = "InitiatedWorkflows"). 
InitiatedWorkflows is list items, every item contains data about wf, for example: 

	Assoc workInfo
	workInfo.workId = workID
	workInfo.subWorkID = subWorkID

## **Event scripts for Tag Service:**

### **KPO: Marketing: Convert doc to pdf**
*Description*: the "ConvertWordInFolderToPdf" tag service method used. 
The workflow attribute "Service Folder Name" must contain the name of the folder whose ID will be passed as a parameter.
The script converts all .doc files in the folder.

### **KPO: Marketing: Convert xls to pdf by Spire**
*Description*: the "ConvertExcelInFolderToPdfBySpire" tag service method used. 
The workflow attribute "Service Folder Name" must contain the name of the folder whose ID will be passed as a parameter.
The script converts all .xls files in the folder.

### **KPO: Marketing: Convert xls to pdf in attachments**
*Description*: the "ConvertExcelInFolderToPdfBySpire" tag service method used. 
The script converts all .xls files in Attachments.

### **KPO: Marketing: Convert xls sheet to pdf in attachments**
*Description*: the "ConvertExcelInFolderToPdfBySpire" tag service method used. 
The workflow attribute "ConvertSheetName" must contain the name of the sheet to be converted.

### **KPO: Marketing: Generate document from template Post**
*Description*: the "/api/values/document" tag service method used. 
The workflow attribute "Service Folder Name" must contain the name of the folder whose ID will be passed as a parameter.
The workflow attribute "Initiation Name" must contain the file name.
The workflow attribute "TemplateName" must contain the template name.
The script converts all .doc files in the folder.

## **Request Handlers for Tag Service Methods for WF Buttons:**
*Description*: For adding button in WF User Step settings -> Permissions -> CSUI Custom buttons
*Settings example*: 
 Text: Update PDF | Action url: | Func: kpomarketing.RegeneratePDFDoc

 **Request Handler name      | The functionality is similar to the event script**
 
 RegeneratePDFDoc          | KPO: Marketing: Convert doc to pdf
 
 RegeneratePDFXls          | KPO: Marketing: Convert xls to pdf by Spire
 
 RegeneratePDFXlsAttach    | KPO: Marketing: Convert xls to pdf in attachments
 
 RegeneratePDFXlsSheet     | KPO: Marketing: Convert xls sheet to pdf in attachments
 
 RegenerateDocTemplatePost | KPO: Marketing: Generate document from template Post
 

