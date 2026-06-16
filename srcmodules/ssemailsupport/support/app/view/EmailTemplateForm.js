Ext.define('app.view.EmailTemplateForm', {
	extend:	'Ext.window.Window',
	alias:	'widget.EmailTemplateForm',
	requires: ['Ext.form.Panel'],
	title	: 'Template edit',
	width	: 600,
	height	: 400,
	modal	: true,
	config: {recordIndex : 0,
				action : ''},
	constructor: function (config) {
		//console.log('EmailTemplateForm Controller inited. ');
		//this.initConfig(config);
		return this.callParent(arguments);
	},
	
	clearForm: function () {
		this.getForm().getFields().each(function (field) {
			field.validateOnChange = false;
			field.setValue('');
			field.resetOriginalValue();
		});
	},
	initComponent: function () {
		
		Ext.apply(this, {
			id: 'EmailTemplateFormId',
			title: 'Email template information',
			resizable: true,
			collapsible: true,
			bodyPadding: '5',
			buttonAlign: 'center',
			border: false,
			trackResetOnLoad: true,
			layout: {
				type: 'fit'
			},
			defaults: {
				xtype: 'textfield',
				msgTarget: 'side',
				labelAlign: 'left',
				labelStyle: 'font-weight:bold'
			},
			items: [{
				xtype: 'form',
			   // padding: 5,
				border: false,
				layout: 'vbox',
				defaultType: 'textfield',
				//width: '100%',
				url: urlPrefix,
				fieldDefaults: {
					labelAlign: 'left',
					labelStyle: 'font-weight:bold',
					margin: 5
				},
				items: [{	value: 'ssemailsupport.UpdateEmailTemplate',
				 			hidden: true,
				 			name: 'func' 
				 		}, {
							fieldLabel: 'ID',
							name: 'ID',
							hidden: true
						}, {
							fieldLabel: 'Notification ID',
							name: 'TemplateID',
							allowBlank: false,
							maxLength: 24,
							regexText:'Only english symbols without spaces permitted',
							regex: /^[a-zA-Z\d]+$/,
							width: '100%'
						}, 
						{
							fieldLabel: 'Notification name',
							name: 'Name',
							maxLength: 50,
							allowBlank: false,
							width: '100%'
						}, {
							fieldLabel: 'Subject',
							name: 'Subject',
							width: '100%'
						}, {
							xtype	: 'htmleditor',
							enableColors: true,
							enableAlignments: true,
							grow	: true,
							fieldLabel: 'Template',
							name: 'Message',
							labelAlign:'top',
							width: '100%',
							flex: 1
				} ]
			} ],
			buttons: [
				{ text: 'Save',
					itemId: 'btnUpdate',
					action: 'edit'
				},
				{ text: 'Close',
					itemId: 'btnClose',
					handler: function () { this.up('window').close(); }
				}]
		});
		
		this.on("show", this.OnShow ,this);
		
		this.callParent(arguments);
	},
	OnShow: function(win){
		if (Ext.isChrome) {
			window.setTimeout(function(){
				win.setSize(win.getWidth()+1, win.getHeight()+1);
				}, 1000);
		}
	}
});