Ext.define('app.controller.EmailTemplates', {
	extend:	'Ext.app.Controller',
	stores	: ['app.store.EmailTemplates'],
	views	: ['app.view.EmailTemplateList', 'app.view.EmailTemplateForm'],
	refs	: [{
			ref	: 'formWindow',
			xtype	: 'EmailTemplateForm',
			selector: 'EmailTemplateForm',
			autoCreate: true
		}, {
			ref	 : 'listWindow',
			xtype : 'EmailTemplateList',
			selector: 'EmailTemplateList',
			autoCreate: true
	} ],
	init: function() {
		var this_app = SSEMailSupport.app;
		
		Ext.EventManager.onWindowResize(function () {
			var width = Ext.getBody().getViewSize().width;
			var height = Ext.getBody().getViewSize().height;
			this.w_height = Ext.getBody().getViewSize().height;
			this_app.tepmlatesForm.setHeight( this_app.getHeight(this.w_height - this_app.headHeight ) );
			this_app.tepmlatesForm.setWidth( width - 30 );
		});
		
		this.control( {
			'EmailTemplateList > toolbar > button[action=add]': {
				click: this.showEditForm
			},
			'EmailTemplateList > toolbar > button[action=delete]': {
				click: this.doDeleteTempl
			},
			'EmailTemplateList': {
				itemdblclick: this.onRowdblclick
			},
			'EmailTemplateForm button[action=edit]': {
				click: this.doAddTempl
			}
		});
	},
	setFilters: function () {
		var this_app = SSEMailSupport.app;
		var dockedItems = this_app.tepmlatesForm.getDockedItems();
		var ditem, filtersPanel = null;
		for ( ditem in dockedItems ){
			if( dockedItems[ditem].id == 'filtersPanel'){
				filtersPanel = dockedItems[ ditem ];
				break;
			}
		};
		var resObj = []
		if( filtersPanel ) {
			var items = filtersPanel.items.items;
			var pitem, filterObj = null;
			for ( pitem in items ) {
				
				if( items[ pitem ].xtype === 'textfield' ) {
					filterObj = items[ pitem ];
					var obj = {};
					obj[ filterObj.id ] = filterObj.value
					resObj.push( obj );
				}
			}
			if( resObj.length > 0 ) {
				// add to store external params and reload store
				var store = this.getListWindow().store;
				var ecxtraParams = store.getProxy().extraParams;
				ecxtraParams['filtersData'] = JSON.stringify( resObj );
				store.getProxy().setExtraParam( ecxtraParams );
				store.reload();
			}
		}
	},
	clearFilters: function () {
		var this_app = SSEMailSupport.app;
		var dockedItems = this_app.tepmlatesForm.getDockedItems();
		var filtersPanel = null;
		for ( ditem in dockedItems ){
			if( dockedItems[ditem].id == 'filtersPanel'){
				filtersPanel = dockedItems[ ditem ];
				break;
			}
		};
		var resObj = []
		if( filtersPanel ) {
			var items = filtersPanel.items.items;
			var filterObj = null;
			for ( pitem in items ) {
				
				if( items[ pitem ].xtype === 'textfield' ) {
					filterObj = items[ pitem ];
					filterObj.setValue( null );
				}
			}
			
			// add cleared filters to store external params and reload store
			var store = this.getListWindow().store;
			var ecxtraParams = store.getProxy().extraParams;
			ecxtraParams['filtersData'] = JSON.stringify( resObj );
			store.getProxy().setExtraParam( ecxtraParams );
			store.reload();
		}
	},
	showEditForm: function () {
		var win = this.getFormWindow();
		win.setTitle('Add template');
		win.setAction('add');
		var mailTemplate = Ext.create("app.model.EmailTemplate");
		win.down('form').loadRecord(mailTemplate);
		win.show();
	},
	onRowdblclick: function (grid, record) {
		var win = this.getFormWindow();
		win.setTitle('Edit template');
		win.setAction('edit');
		win.show();		
		win.down('form').loadRecord(record);
	},
	doAddTempl: function (button) {
		var win	= button.up('window'),
		form	 = win.down('form'),
		record = form.getRecord(),
		values = form.getValues();
		record.set(values);
		var action = win.getAction();
		form1 = form.getForm();
		if ( form1.isValid() ) {
			if (action == 'add') {
				var store = this.getListWindow().store;
				store.add(record);
			}
			form1.submit({
				success: function (form, action){
					var win1	= form.owner.up('window');
					var record = form.getRecord();
					if (typeof action.result.newId !== "undefined") {
				 		 record.data.ID = action.result.newId;
					}
					record.commit();
					win1.close();
				},
				failure: function(form1, action) {
					var errMsg = '';
					try {
						var res = eval( "(" + action.response.responseText + ")");
						errMsg = res.errMsg;
					}
					catch(e){}
						Ext.Msg.alert('Status', errMsg == '' ? 'Failed to save' : errMsg);
				}
			});
		}
	},
	
	doDeleteTempl: function ( button ) {
		var grid = this.getListWindow();
		var sm = grid.getSelectionModel();
		var rs = sm.getSelection();
		if (!rs.length) {
			Ext.Msg.alert('Informattion', 'Template does not selected');
			return;
		}
		Ext.Msg.confirm('Delete template', 'Do you want to delete template?', function( button ) {
			if ( button == 'yes' ) {
				Ext.Ajax.request( {
					url: urlPrefix + '?func=ssemailsupport.DeleteEmailTemplate&ID=' + rs[0].data.ID,
					success: function(response) {
						
						var res = eval( "(" + response.responseText + ")");
						if (res.success) {
							grid.store.remove(rs[0]);
						}
					}
				} );
			}
		});
	}
});