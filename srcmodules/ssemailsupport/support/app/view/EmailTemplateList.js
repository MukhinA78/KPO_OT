Ext.define('app.view.EmailTemplateList', {
	extend: 'Ext.grid.Panel',
	alias: 'widget.EmailTemplateList',
	title: 'Notification templates',
	store: 'app.store.EmailTemplates',
	layout:{
		type:'fit',
		align:'stretch'
	},
	dockedItems: [{
		xtype:'panel',
		id: 'filtersPanel',
		layout:'hbox',
		items:[
			{	xtype: 'textfield',
				id: 'TemplateID',
				emptyText: 'Template ID'
			},
			{	xtype: 'textfield',
				id: 'TemplateName',
				emptyText: 'Template name'
			},
			{	xtype: 'button',
				text:'Find',
				handler: function() {
					var ctrl = SSEMailSupport.app.getController('app.controller.EmailTemplates');
					if( ctrl ){
						ctrl.setFilters();
					}
				}
			}, {xtype: 'button',
				text:'Clear',
				handler: function() {
					var ctrl = SSEMailSupport.app.getController('app.controller.EmailTemplates');
					if( ctrl ){
						ctrl.clearFilters();
					}
				}
			}
		] } ], 
	bbar:[
		"->",{
			xtype: "pagingtoolbar",
			store: "app.store.EmailTemplates",
			displayMsg:  "<b style='color:blue;'>" + gv.recordsFromToAllXLATEMsg + "</b>",
			beforePageText: gv.pageXLATEMsg,
			afterPageText : gv.ofXLATEMsg,
			emptyMsg: "<b style='color:#FF7755;'>" + gv.notRecordsXLATEMsg + "</b>",
			displayInfo: true
	} ],
	initComponent: function () {
		this.tbar = [{
			text	: 'Add template',
			action  : 'add',
			iconCls : 'templ-add'
		}, {
			text	: 'Delete template',
			action  : 'delete',
			iconCls: 'templ-del'
		}];
		this.columns = [
			{ header: 'ID', dataIndex: 'ID', width: 1 },
			{ header: 'Template ID', dataIndex: 'TemplateID', width: 100 },
			{ header: 'Template name', dataIndex: 'Name', width: 200 },
			{ header: 'Subject', dataIndex: 'Subject', width: 200 },
			{ header: 'Template', dataIndex: 'Message', flex: 1 }
		];
		this.callParent(arguments);
	}
} );