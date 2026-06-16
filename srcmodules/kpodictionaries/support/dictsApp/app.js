if(!Object.keys) {
	Object.keys = function(obj) {
		var keys = [];
		for (var i in obj) {
			if (obj.hasOwnProperty(i)) {
				keys.push(i);
			}
		}
		return keys;
	};
};

Ext.override(Ext.form.ComboBox, {
	validateValue : function(value) {
		var errs = this.getErrors(value);
		var error = errs[0];
		if (error == undefined) {
			return true;
		} else {
			this.markInvalid( dictsTr.RequireFillingXLATEMsg );
			return false;
		}
	}
});

Ext.grid.RowEditor.prototype.cancelBtnText = dictsTr.CancelXLATEMsg;
Ext.grid.RowEditor.prototype.saveBtnText = dictsTr.SaveDataXLATEMsg;

var MyMessage = Ext.MessageBox;

MyMessage.buttonText={
	cancel: dictsTr.CancelXLATEMsg,
	no: dictsTr.NoXLATEMsg,
	ok: 'OK',
	yes: dictsTr.YesXLATEMsg
};

function RenderTextAreaFunc( value, metaData, record, rowIndex, colIndex, store ) {
	
	value = value.replace( /\</g, '&lt' );
	value = value.replace( /\>/g, '&gt' );
	value = value.replace( /\\n/g, '</br>' );
	value = value.replace( / /g, '&nbsp' );
	return Ext.String.format('<div style="white-space: pre-line;white-space: -moz-pre-wrap;white-space: -pre-wrap;white-space: -o-pre-wrap;word-wrap: break-word;">{0}</div>', value);
};

function wordWrap ( id ) {
	var str = document.getElementById('in_wrap');
	var IE = (navigator.userAgent.toLowerCase().indexOf('msie') != -1);
	if (!IE) {
		var tempObj = document.createElement('div');
		tempObj.id = 'out_wrap'; tempObj.style.display = 'none';
		document.getElementsByTagName('body')[0].appendChild(tempObj);
		for (var i=0; i<str.innerHTML.length; i++) {
			tempObj.innerHTML += str.innerHTML[i]+'Ã¢â‚¬â€¹&amp;#8203;';
		}
		str.innerHTML = tempObj.innerHTML;
		document.body.removeChild(tempObj);
	} else {
		str.style.wordWrap = 'break-word'; 
		str.style.width = '200px';
	}
};

Ext.onReady(function() {
	Ext.application({
		name: 'KPODictionaries',
		enableQuickTips: true,
		appFolder: gVars.imgModPrefix + '/dictsApp',
		controllers: ['main', 'cascad', 'exportImport'],
		models: [
			'currentDictionaryDataModel',
			'dictAttrsModel',
			'dictFiltersModel',
			'dictsModel',
			'editSysReferenceAttrDataModel',
			'permissionsModel',
			'mainDictsModel',
			'secondaryDictsModel'
		],
		stores: [
			'currentDictionaryStore',
			'secondaryDictionaryStore',
			'editDictAttrStore',
			'primaryDictAttrStore',
			'dictAttrStore',
			'dictFiltersStore',
			'dictsEditStore',
			'subTypeStore',
			'conditionsStore',
			'andOrStore',
			'permissionsStore',
			'mainDictsStore',
			'secondaryDictsStore',
			'dictsStoreForPrimarySelect'
		],
		permissions:{addDel: 0, modify: 0, see: 0},
		isAdmin:gVars.isAdmin,
		AttrsChange: false,
		EditAttrsChange: false,
		DictChange: false,
		DictAttrChange: false,
		currentDictionaryStore: [],
		editDictAttrStore:[],
		primaryDictAttrStore:[],
		dictsStore: [],
		dictAttrStore: [],
		dictsEditStore: [],
		permissionsStore: [],
		mainDictsStore:[],
		dictsStoreForPrimarySelect:[],
		currentColumnsData: null,
		AddDictionaryValueWin: null,
		currentPrimaryKey: null,
		currentSysAttrPrimaryKey: null,
		CurrentMultiLingualPrefix: "",
		oldCurrentDictionaryStructure: null,
		AddDictForm: null,
		MyMessage: null,
		SelectedDictStrureData: null,
		selectRolePopUpWindow: null,
		wPopUpWindowRole:null,
		eventRoleInterval:null,
		currentDictExtraParams:{},
		primaryDictExtraParams:{},
		launch: function() {
			this.mainController = this.getController('main');
			this.cascadController = this.getController('cascad');
			this.exportImportController = this.getController('exportImport');
			this.currentDictionaryStore = Ext.create('KPODictionaries.store.currentDictionaryStore');
			this.editDictAttrStore = Ext.create('KPODictionaries.store.editDictAttrStore');
			this.primaryDictAttrStore = Ext.create('KPODictionaries.store.primaryDictAttrStore');
			this.dictAttrStore = Ext.create('KPODictionaries.store.dictAttrStore');
			this.dictsEditStore = Ext.create('KPODictionaries.store.dictsEditStore');
			this.dictsStore = Ext.create('KPODictionaries.store.dictsStore');
			this.subTypeStore = Ext.create('KPODictionaries.store.subTypeStore');
			this.conditionsStore = Ext.create('KPODictionaries.store.conditionsStore');
			this.andOrStore = Ext.create('KPODictionaries.store.andOrStore');
			this.permissionsStore = Ext.create('KPODictionaries.store.permissionsStore');
			this.dictFiltersStore = Ext.create('KPODictionaries.store.dictFiltersStore');
			this.mainDictsStore = Ext.create('KPODictionaries.store.mainDictsStore');
			this.dictsStoreForPrimarySelect = Ext.create('KPODictionaries.store.dictsStoreForPrimarySelect');
			this.secondaryDictsStore = Ext.create('KPODictionaries.store.secondaryDictsStore');
			this.cellEditing = Ext.create('Ext.grid.plugin.CellEditing', {
				clicksToEdit: 1
			});
			
			this.attrDisplayTypesData = [
				[0, dictsTr.ViewWhithFieldsNameXLATEMsg],
				[1, dictsTr.ViewWhithFieldsDividerLATEMsg]
			];
			
			this.attrTypesData = [
				['Integer', dictsTr.IntegerAttrTypeXLATEMsg],
				['String', dictsTr.StringrAttrTypeLATEMsg],
				['LongString', dictsTr.MultiStringAttrTypeXLATEMsg],
				['Date', dictsTr.DateAttrTypeXLATEMsg],
				['ObjectRef', dictsTr.SystemAttrTypeXLATEMsg],
				['DictRef', dictsTr.DictRefAttrTypeXLATEMsg],
				['UserAndGroups', dictsTr.DictUGAttrTypeXLATEMsg]
			]; 
			
			this.DateFormats = [
				'Y-m-d',
				'Y/m/d',
				'Y.m.d',
				'd-m-Y',
				'd/m/Y',
				'd.m.Y'
			];
			
			this.dictTypeData = [
				[0, dictsTr.SimpleDictXLATEMsg],
				[1, dictsTr.CompoundDictXLATEMsg]
			];
			
			$.extend( this, {
				rowEditingAttrs : Ext.create('Ext.grid.plugin.RowEditing', {
					clicksToMoveEditor: 1,
					errorSummary: false,
					autoCancel: false,
					listeners: {
						edit: function(editor, context, eOpts) {
							//var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
							var currentDictionaryID = KPODictionaries.app.currentDictExtraParams.currentDictionaryID;
							if ( currentDictionaryID > 0 ){
								KPODictionaries.app.mainController.doRequest( {
									func		: "kpodictionaries.UpdateAttrsValuesToDictionary",
									"DictID"	: currentDictionaryID,
									"Value"	: JSON.stringify( context.record.data )
								} )
								.then( function( res ) {
									if( !res.ok ) {
										throw new Error( res.errMsg );
									}
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ValueSavedSuccessXLATEMsg );
									KPODictionaries.app.currentDictionaryStore.getProxy().extraParams = KPODictionaries.app.currentDictExtraParams;
									KPODictionaries.app.currentDictionaryStore.load();
									KPODictionaries.app.EditAttrsChange = false;
								} )
								.caught( function( err ) {
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ValueSavedErrorXLATEMsg + ' ' + 'Error: ' + err.message  );
								} );
							} else {
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
							}
						}
					}
				} ),
				rowEditing : Ext.create('Ext.grid.plugin.RowEditing', {
					clicksToMoveEditor: 1,
					errorSummary: false,
					autoCancel: false	
				} ),
				rowEditingData : Ext.create('Ext.grid.plugin.RowEditing', {
					clicksToMoveEditor: 1,
					errorSummary: false,
					//autoCancel: false,
					listeners: {
						edit: function(editor, context, eOpts) {
							
							var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
							if ( selectedRow.length > 0 ){
								var params = {
									func		: "kpodictionaries.SaveValueToDictionary",
									"DictInternalName"	: selectedRow[0].data.InternalName,
									"DictID"	: selectedRow[0].data.ID,
									"Value"	: JSON.stringify( context.record.data )
								};
								KPODictionaries.app.mainController.doRequest( params )
								.then( function( data ) {
									// data.value
								} )
								.caught( function( err ) {
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message );
								} );
							} else {
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
							}
						}
					}
				} ),
			} );
			
			$.extend( this, {
				permissionsGrid : Ext.create('Ext.grid.Panel', {
					region:'center',
					align: 'stretch',
					tooltip: dictsTr.DictionaryDataXLATEMsg,
					store: KPODictionaries.app.permissionsStore,
					rootVisible:false,
					bodyStyle: 'background-color:white',
					border: 1,
					//minTabWidth: 150,
					//items: tabs,
					hideHeaders: false,
					scroll: true,
					columnLines: true,
					loadMask: true,
					columns: [{
						header: 'DictID',
						dataIndex: 'DictionaryID',
						hidden: true,
						width: 160
					},{
						header: 'RecordID',
						dataIndex: 'RecordID',
						hidden: true,
						width: 160,
						flex: 1
					},{
						header: 'RoleName',
						dataIndex: 'RoleName',
						width: 160,
						flex: 1
					},{
						header: 'RoleType',
						dataIndex: 'RoleType',
						width: 160
					},{
						xtype : 'actioncolumn',
						header : '',
						width : 50,
						align : 'center',
						items : [
							{
								icon: imgModPrefix +'/img/delete.gif',
								tooltip : 'Set permissions',
								handler : function (grid, rowIndex, colIndex, item, e, record) {
									var data = record.data;
									KPODictionaries.app.mainController.delPermission( data.DictionaryID, data.RecordID, data.RoleID )
									.then( function( data ){
										KPODictionaries.app.permissionsStore.reload();
									} )
									.caught( function( err ){
										alert(err);
									} )
								}
							}
						]
					}],
					viewConfig: {
						loadMask: {
							msg: dictsTr.LoadingDataXLATEMsg
						}
					}
				} )
			});
			
			
			$.extend( this, {
				EditRecordPermissionsWindow : Ext.create('widget.window',{
					title: dictsTr.InputNameXLATEMsg,
					icon: imgModPrefix +'/img/2-guys.gif',  // Use a URL in the icon config
					tooltip: dictsTr.InputNameXLATEMsg,
					autoHeight: true,
					autoScroll: true,
					maximizable: false,
					bodyCls:'red',
					bodyPadding:'10px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width:600,
					height:450,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					items: KPODictionaries.app.permissionsGrid,
					bbar:[{
						xtype: 'button',
						icon: imgModPrefix +'/img/add_row.gif',
						text: dictsTr.AddRecordDataXLATEMsg,
						tooltip: dictsTr.AddRecordDataXLATEMsg,
						handler: function() {
							
							var dictID = KPODictionaries.app.EditRecordPermissionsWindow.editDictID,
								recordID = KPODictionaries.app.EditRecordPermissionsWindow.recordID;
							
							KPODictionaries.app.mainController.addPermission( dictID, recordID )
							.then( function( data ){
								KPODictionaries.app.permissionsStore.reload();
							} )
							.caught( function( err ){
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message );
							} )
						}		
					}],
					listeners: {
						show:function(){
							Ext.getCmp( "LocationNameID_" + CurrentLocale ).focus(false, 200);
						},
						close: function() {
							var i = 0;
							for ( i = 0; i < LocalesList.length; i++ ) {
								Ext.getCmp( "LocationNameID_" + LocalesList[ i ] ).setValue('');
							}
						}
					 }
				} ),
				LocaleNameWindow : Ext.create('widget.window', {
					title: dictsTr.InputNameXLATEMsg,
					icon: imgModPrefix +'/img/2-guys.gif',  // Use a URL in the icon config
					tooltip: dictsTr.InputNameXLATEMsg,
					autoHeight: true,
					autoScroll: true,
					maximizable: false,
					bodyCls:'red',
					bodyPadding:'10px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width:500,
					height:150,
					layout:'vbox',
					items: KPODictionaries.app.mainController.getLocationsFields(),
					bbar:[{
						xtype: 'button',
						icon: imgModPrefix +'/img/16_sendforreview.gif',
						text: dictsTr.FillXLATEMsg,
						tooltip: dictsTr.FillXLATEMsg,
						handler: function() {
							var i = 0;
							var fillOK = true;
							for ( i = 0; i < LocalesList.length; i++ ) {
								Ext.getCmp( KPODictionaries.app.CurrentMultiLingualPrefix + "ID_" + LocalesList[i]).setValue( Ext.getCmp("LocationNameID_" + LocalesList[i]).getValue() );
								if ( !Ext.getCmp("LocationNameID_" + LocalesList[i]).isValid() )
									fillOK = false
							}
							if ( fillOK )
								KPODictionaries.app.LocaleNameWindow.close();
							else{
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.RequiredFieldsIsNotFillXLATEMsg );
							}
						}
					}],
					listeners: {
						show:function(){
							Ext.getCmp( "LocationNameID_" + CurrentLocale ).focus(false, 200);
						},
						close: function() {
							var i = 0;
							for ( i = 0; i < LocalesList.length; i++ ) {
								Ext.getCmp( "LocationNameID_" + LocalesList[ i ] ).setValue('');
							}
						}
					 }
				} ),
				DictFiltersForm : Ext.widget('form', {
					width: Ext.getBody().getViewSize().width - 50,
					maxWidth: 1300,
					border: false,
					id:	"DictFiltersForm_ID",
					//bodyPadding: 5,
					bodyStyle: 'background-color:white',
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					fieldDefaults: {
						labelAlign: 'top',
						labelWidth: 100,
						labelStyle: 'font-weight:bold'
					},
					items: [ {
						xtype: 'grid',
						id:'DictionaryFiltersData___ID',
						//title: dictsTr.DictionaryFiltersXLATEMsg, // Dictionary filters
						height: 200,
						bodyStyle: 'background-color:white',
						store: KPODictionaries.app.dictFiltersStore,
						plugins: [KPODictionaries.app.cellEditing],
						tbar: [{
							text: dictsTr.AddNewFilterXLATEMsg, // Add filter
							handler : function() {
								
								KPODictionaries.app.mainController.addNewFilter();
							}
						}],
						columns: [{
							header: dictsTr.SecondaryAttributeIDXLATEMsg, //Secondary dictionary attribute ID
							dataIndex: 'SecondaryAttributeID',
							maxWidth: 160,
							flex: 1,
							renderer : function (value) {
								var record = KPODictionaries.app.editDictAttrStore.findRecord("AttributeID",value);
								if( record ){
									return record.data[ 'AttrName_' + CurrentLocale ]
								}
								return null
							},
							editor: new Ext.form.field.ComboBox({
								typeAhead: true,
								triggerAction: 'all',
								selectOnTab: true,
								id: "secondaryDictAttrStore_ID",
								store: KPODictionaries.app.editDictAttrStore,
								lazyRender: true,
								listClass: 'x-combo-list-small',
								valueField:'AttributeID',
								displayField:'AttrName_' + CurrentLocale
							})
						}, {
							header: dictsTr.ConditionXLATEMsg, // Condition
							dataIndex: 'Condition',
							width: 160,
							flex: 1,
							renderer : function (value) {
								var record = KPODictionaries.app.conditionsStore.findRecord("ID",value);
								if( record ){
									return record.data.Name
								}
								return null
							},
							editor: new Ext.form.field.ComboBox({
								typeAhead: true,
								triggerAction: 'all',
								selectOnTab: true,
								store: KPODictionaries.app.conditionsStore,
								lazyRender: true,
								listClass: 'x-combo-list-small',
								valueField:'ID',
								displayField:'Name'
							})
						}, {
							header: dictsTr.PrimaryAttributeIDXLATEMsg, //Primary dictionary attribute ID
							dataIndex: 'PrimaryAttributeID',
							maxWidth: 160,
							flex: 1,
							renderer : function (value) {
								var record = KPODictionaries.app.primaryDictAttrStore.findRecord("AttributeID",value);
								if( record ){
									return record.data[ 'AttrName_' + CurrentLocale ]
								}
								return null
							},
							editor: new Ext.form.field.ComboBox({
								typeAhead: true,
								triggerAction: 'all',
								selectOnTab: true,
								id: "primaryDictAttrStore_ID",
								store: KPODictionaries.app.primaryDictAttrStore,
								lazyRender: true,
								listClass: 'x-combo-list-small',
								valueField:'AttributeID',
								displayField:'AttrName_' + CurrentLocale
							})
						}, {
							header: dictsTr.AndOrXLATEMsg, //And/Or
							dataIndex: 'AndOr',
							width: 160,
							flex: 1,
							renderer : function (value) {
								var record = KPODictionaries.app.andOrStore.findRecord("ID",value);
								if( record ){
									return record.data.Name
								}
								return null
							},
							editor: new Ext.form.field.ComboBox({
								typeAhead: true,
								triggerAction: 'all',
								selectOnTab: true,
								store: KPODictionaries.app.andOrStore,
								lazyRender: true,
								listClass: 'x-combo-list-small',
								valueField:'ID',
								displayField:'Name'
							})
						}, {
							xtype: 'actioncolumn',
							width:30,
							sortable: false,
							items: [{
								icon: imgModPrefix +'/img/delete.gif',
								tooltip: 'Delete',
								handler: function(grid, rowIndex, colIndex) {
									KPODictionaries.app.dictFiltersStore.removeAt(rowIndex);
								}
							}]
						}],
						selModel: {
							selType: 'cellmodel'
						}
					}]
				} ),
				EditCascadeFiltersForDictionaryWindow : Ext.create('widget.window',{
					title: dictsTr.EditCascadeFiltersForDictionaryXLATEMsg,
					icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
					tooltip: dictsTr.EditCascadeFiltersForDictionaryXLATEMsg,
					autoHeight: true,
					autoScroll: true,
					maximizable: false,
					bodyCls:'red',
					bodyPadding:'0px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width: 800,
					minHeight: 300,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					bbar: [ {
							text: dictsTr.SaveDataXLATEMsg, //Change
							icon: imgModPrefix +'/img/iconsave.png',
							tooltip: dictsTr.SaveDataXLATEMsg,
							handler: function() {
								KPODictionaries.app.mainController.saveCascadeFiltersData( 
									KPODictionaries.app.dictFiltersStore.data.items,
									KPODictionaries.app.currentDictExtraParams.currentDictionaryID,
									KPODictionaries.app.primaryDictExtraParams.currentDictionaryID );
							}
						},{
							text: dictsTr.CloseXLATEMsg, //Cancel
							icon: imgModPrefix +'/img/iconcancel.png',
							tooltip: dictsTr.CloseXLATEMsg,
							handler: function() {
								KPODictionaries.app.EditCascadeFiltersForDictionaryWindow.close();
							}
						}
					],
					listeners: {
						beforeshow:function(){
							/*
							KPODictionaries.app.editDictAttrStore.getProxy().extraParams = KPODictionaries.app.currentDictExtraParams;
							KPODictionaries.app.primaryDictAttrStore.getProxy().extraParams = KPODictionaries.app.primaryDictExtraParams;
							KPODictionaries.app.dictFiltersStore.getProxy().extraParams = {
								primaryDictionaryID : KPODictionaries.app.primaryDictExtraParams.currentDictionaryID,
								secondaryDictionaryID : KPODictionaries.app.currentDictExtraParams.currentDictionaryID
							};
							KPODictionaries.app.editDictAttrStore.load();
							KPODictionaries.app.primaryDictAttrStore.load();
							KPODictionaries.app.dictFiltersStore.load();
							
							KPODictionaries.app.EditCascadeFiltersForDictionaryWindow.add( KPODictionaries.app.DictFiltersForm );
							*/
						},
						beforeclose:function(win) {
							
						},
						close: function() {
							Ext.getCmp( "secondaryDictAttrStore_ID" ).getStore().removeAll();
							Ext.getCmp( "primaryDictAttrStore_ID" ).getStore().removeAll();
							Ext.getCmp( "DictionaryFiltersData___ID" ).getStore().removeAll();
							this.remove('DictFiltersForm_ID',false);
						}
					}
				} ),
				EditDictionaryStructureWindow : Ext.create('widget.window',{
					title: dictsTr.EditStructDataOfDictionaryXLATEMsg,
					icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
					tooltip: dictsTr.EditStructDataOfDictionaryXLATEMsg,
					autoHeight: true,
					autoScroll: false,
					maximizable: false,
					bodyCls:'red',
					bodyPadding:'0px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width: 800,
					minHeight: 300,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					bbar: [{
							text: dictsTr.SaveDataXLATEMsg, //save
							icon: imgModPrefix +'/img/iconsave.png',
							tooltip: dictsTr.CreateXLATEMsg,
							handler: function() {
								//KPODictionaries.app.mainController.ChangeSelectedDictionary();
								KPODictionaries.app.mainController.loadMaskShow( KPODictionaries.app.EditDictionaryStructureWindow )
								return Promise.all(	[	KPODictionaries.app.mainController.ChangeSelectedDictionary(),
														KPODictionaries.app.mainController.ChangeMainDictionariesForFilters() ] )
								.spread( function( res1, res2 ) {
									if( !res1.ok ) {
										throw new Error(res1.errMsg )
									}
									if( !res2.ok ) {
										throw new Error(res2.errMsg )
									}
									return;
								} )
								.then( function() {
									setTimeout( function(){
										KPODictionaries.app.mainController.loadMaskClose();
										var dockedItems = KPODictionaries.app.dictPanel.getDockedItems();
										for ( ditem in dockedItems ) {
											if( dockedItems[ditem].id == 'filtesPanelID') {
												KPODictionaries.app.dictPanel.removeDocked( dockedItems[ditem], true );
											}
										}
										KPODictionaries.app.dictPanel.getStore().removeAll();
										KPODictionaries.app.dictPanel.reconfigure( null, [] );
										KPODictionaries.app.dictList.getStore().reload();
										KPODictionaries.app.dictList.getView().refresh();
										KPODictionaries.app.EditDictionaryStructureWindow.close();
										Ext.Msg.alert( "", dictsTr.ValueSavedSuccessXLATEMsg );
									} );
									return null;
								} )
								.caught( function( err ) {
									setTimeout( function() {
										KPODictionaries.app.mainController.loadMaskClose();
										Ext.Msg.alert( dictsTr.WarninXLATEMsg, err.message );
									} );
								} )
							}
						}, {
							text: dictsTr.EditCascadeFiltersXLATEMsg, //Cascade filters edit
							icon: imgModPrefix +'/img/edit.gif',
							tooltip: dictsTr.EditCascadeFiltersXLATEMsg,
							handler: function() {
								if( !KPODictionaries.app.primaryDictExtraParams.currentDictionaryID ) {
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, "No one of primary dictionaries is not select." );
									return
								}
								KPODictionaries.app.editDictAttrStore.getProxy().extraParams = KPODictionaries.app.currentDictExtraParams;
								KPODictionaries.app.primaryDictAttrStore.getProxy().extraParams = KPODictionaries.app.primaryDictExtraParams;
								KPODictionaries.app.dictFiltersStore.getProxy().extraParams = {
									primaryDictionaryID : KPODictionaries.app.primaryDictExtraParams.currentDictionaryID,
									secondaryDictionaryID : KPODictionaries.app.currentDictExtraParams.currentDictionaryID
								};
								
								KPODictionaries.app.mainController.loadMaskShow( KPODictionaries.app.EditDictionaryStructureWindow );
								//
								KPODictionaries.app.f1 = function(){
									KPODictionaries.app.editDictAttrStore.removeListener( 'load', KPODictionaries.app.f1 );
									KPODictionaries.app.primaryDictAttrStore.addListener( 'load', KPODictionaries.app.f2 );
									KPODictionaries.app.primaryDictAttrStore.load();
								};
								KPODictionaries.app.f2 = function(){
									KPODictionaries.app.primaryDictAttrStore.removeListener( 'load', KPODictionaries.app.f2 );
									KPODictionaries.app.dictFiltersStore.addListener( 'load', KPODictionaries.app.f3 );
									KPODictionaries.app.dictFiltersStore.load();
								};
								KPODictionaries.app.f3 = function(){
									KPODictionaries.app.dictFiltersStore.removeListener( 'load', KPODictionaries.app.f3 );
									KPODictionaries.app.EditCascadeFiltersForDictionaryWindow.add( KPODictionaries.app.DictFiltersForm );
									KPODictionaries.app.EditCascadeFiltersForDictionaryWindow.show();
									KPODictionaries.app.mainController.loadMaskClose();
								};
								//
								KPODictionaries.app.editDictAttrStore.addListener( 'load', KPODictionaries.app.f1 );
								KPODictionaries.app.editDictAttrStore.load();
							}
						}, {
							text: dictsTr.CloseXLATEMsg, //Cancel
							icon: imgModPrefix +'/img/iconcancel.png',
							tooltip: dictsTr.CloseXLATEMsg,
							handler: function() {
								KPODictionaries.app.EditDictionaryStructureWindow.close();
							}
						}
					],
					listeners: {
						show:function(){
							KPODictionaries.app.DictChange = false;
							KPODictionaries.app.oldCurrentDictionaryStructure = KPODictionaries.app.mainController.getJsonStrDictionatyStructure();
						},
						beforeclose:function(win) {
							if( KPODictionaries.app.DictChange ) {
								if(win.closeMe) {
									win.closeMe = false;
									return true;
								}
								MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.CloseWindowXLATEMsg, function(btn) {
									if('yes' === btn) {
										win.closeMe = true;
										win.close();
									}
								})
								return false;
							} else return true;
						},
						close: function() {
							Ext.getCmp( "DictType___ID" ).setValue( 0 );
							try{
								for ( el in LocalesList ) {
									Ext.getCmp( "DictionaryID_" + LocalesList[el] ).setValue( null );
									Ext.getCmp( "DictionaryDescrID_" + LocalesList[el] ).setValue( null );
								}
							} catch(e){
							}
							Ext.getCmp( "DictTableName___ID" ).setValue( "PMEDocsDictionary_" );
							Ext.getCmp( "AttrsGrid___ID" ).getStore().removeAll();
							this.remove('AddDictForm_ID',false);
						}
					}
				} ),
				CreateNewAttrWindow : Ext.create('widget.window',{
					
					dictIsCreated: false,
					title: dictsTr.CreateAttrDictionaryAttrXLATEMsg,
					icon: imgModPrefix +'/img/note.gif',  // Use a URL in the icon config
					tooltip: dictsTr.CreateAttrDictionaryAttrXLATEMsg,
					autoHeight: true,
					autoScroll: true,
					maximizable: false,
					bodyCls:'red',
					bodyPadding:'10px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width: 700,
					height: 400,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					items: [ {
							xtype: 'textfield',
							id: 'AttributeEdit___ID',
							fieldLabel: 'AttributeID',
							labelAlign: 'top',
							labelWidth: 100,
							hidden: true,
							value: 0,
							labelStyle: 'font-weight:bold'
						}, {
							xtype: 'panel',
							border:0,
							layout:'hbox',
							headerPosition: 'top',
							align: 'stretch',
							bodyStyle: 'background-color:white',
							items: KPODictionaries.app.mainController.getLocationsNameItems( 'AttributeName', 'FillAttrtName___ID', dictsTr.NameNewAttributeXLATEMsg, true ) // Ã�ï¿½Ã�Â°Ã�Â¸Ã�Â¼Ã�ÂµÃ�Â½Ã�Â¾Ã�Â²Ã�Â°Ã�Â½Ã�Â¸Ã�Âµ Ã‘ï¿½Ã�Â¿Ã‘â‚¬Ã�Â°Ã�Â²Ã�Â¾Ã‘â€¡Ã�Â½Ã�Â¸Ã�ÂºÃ�Â°
						}, {
							xtype: 'combobox',
							id: 'AttrType___ID',
							flex:0,
							fieldLabel: dictsTr.TypeNewAttributeXLATEMsg,
							store: new Ext.data.SimpleStore({
								fields : [
									'Id',
									'Text'
								],
								data:KPODictionaries.app.attrTypesData
							}),
							valueField:'Id',
							displayField:'Text',
							queryMode:'local',
							value: 'String',
							allowBlank: false,
							labelAlign: 'top',
							labelWidth: 100,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								},
								select: function(combo, value) {
									var val = combo.getValue();
									KPODictionaries.app.mainController.checkAttrTypeValue( val );
								}
							}
						}, {
							xtype: 'textfield',
							flex:0,
							id: 'InternalAttrName___ID',
							fieldLabel: dictsTr.InternalAttrNameXLATEMsg,
							//afterLabelTextTpl: required,
							value:"Attr_",
							allowBlank: false,
							labelAlign: 'top',
							labelWidth: 100,
							labelStyle: 'font-weight:bold',
							maskRe: /^[A-Za-z0-9_].*$/,
							validator:function (value) {
								if ( value.length<3 || value.length > 256 || value == "Attr_" ){
									var str = dictsTr.RequireLengthStringXLATEMsg;
									return  str.format( str, 3, 256 )  + " " + dictsTr.ValueNotEqualAttr_XLATEMsg;
								} else {
									if ( !value.match(/^[A-Za-z0-9_]+$/i ) ) {
										return dictsTr.RequireSintaxLengthStringXLATEMsg;
									} else {
										return true;
									}
								}
							},
							listeners:{
								
								change: function( logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'numberfield',
							flex:0,
							id: 'AttrDysplayOrder___ID',
							fieldLabel: dictsTr.AttrDysplayOrderXLATEMsg,
							allowBlank: false,
							labelAlign: 'top',
							labelWidth: 100,
							minValue: 0,
							value: 0,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'numberfield',
							flex:0,
							id: 'AttrSortOrder___ID',
							fieldLabel: dictsTr.SortOrderXLATEMsg,
							allowBlank: false,
							labelAlign: 'top',
							labelWidth: 100,
							minValue: 0,
							value: 10000,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'checkbox',
							flex:0,
							id: 'AttrIsRequired___ID',
							fieldLabel: dictsTr.AttrIsRequiredXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : false,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'checkbox',
							flex:0,
							id: 'AttrIsFiltering___ID',
							fieldLabel: dictsTr.AttrIsFilteringXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'checkbox',
							flex:0,
							id: 'AttrIsShowInTable___ID',
							fieldLabel: dictsTr.AttrIsShowInTableXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'checkbox',
							flex:0,
							id: 'AttrIsShowInChoice___ID',
							fieldLabel: dictsTr.AttrIsShowInChoiceXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'checkbox',
							flex:0,
							id: 'AttrIsShowInAttribute___ID',
							fieldLabel: dictsTr.AttrIsShowInAttributeXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'checkbox',
							flex:0,
							id: 'AttrIsShowInFacet___ID',
							fieldLabel: dictsTr.AttrIsShowInFacetXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'combobox',
							id: 'AttrDisplayType___ID',
							flex:0,
							fieldLabel: dictsTr.TypeNewAttributeXLATEMsg,
							store: new Ext.data.SimpleStore({
								fields : [
									'Id',
									'Text'
								],
								data:KPODictionaries.app.attrDisplayTypesData
							}),
							valueField:'Id',
							displayField:'Text',
							queryMode:'local',
							value: 0,
							allowBlank: false,
							labelAlign: 'top',
							labelWidth: 100,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'textfield',
							id: 'AttrValuesDivider___ID',
							flex:0,
							fieldLabel: dictsTr.AttrValuesDividerXLATEMsg,
							value:" | ",
							allowBlank: true,
							labelAlign: 'top',
							labelWidth: 100,
							labelStyle: 'font-weight:bold',
							//maskRe: /^[A-Za-z0-9_].*$/,
							validator:function (value) {
								if (value.length<0 || value.length>16){
									
									var str = RequireLengthStringXLATEMsg
									return str.format( str, 0, 16 );
								}
								else return true;
							},
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
							
						}, {
							xtype: 'checkbox',
							id: 'AttrIsOrdering___ID',
							flex:0,
							fieldLabel: dictsTr.AttrIsOrderingXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'checkbox',
							id: 'AttrIsAPrimaryKey___ID',
							flex:0,
							fieldLabel: dictsTr.AttrIsAPrimaryKeyXLATEMsg,
							allowBlank: false,
							labelAlign: 'left',
							labelWidth: 630,
							checked : false,
							disabled: true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
								}
							}
						}, {
							xtype: 'combobox',
							id: 'AttrRefSubtypeId___ID',
							//headerPosition: 'top',
							flex:0,
							fieldLabel: dictsTr.RefSubtypeXLATEMsg,
							store: KPODictionaries.app.subTypeStore,
							tpl: '<tpl for="."><div class="x-boundlist-item" >{Img} {Name}</div></tpl>',
							displayTpl: Ext.create('Ext.XTemplate',
								'<tpl for=".">',
								'{Name}', //{Img}
								'</tpl>'
							),
							valueField:'ID',
							displayField:'Name',
							queryMode:'local',
							allowBlank: true,
							labelAlign: 'top',
							labelWidth: 100,
							disabled: true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									
									KPODictionaries.app.DictAttrChange = true;
									Ext.getCmp('AttrRefSubtypeId___ID').clearInvalid();
								}
							}
						}, {
							xtype: 'panel',
							id: 'PanelReferenceRootObject___ID',
							border:0,
							flex:0,
							layout: {
								type: 'vbox',
								align: 'stretch'
							},
							headerPosition: 'top',
							align: 'stretch',
							bodyStyle: 'background-color:white',
							items: [ {
								xtype: 'numberfield',
								id: 'ReferenceRootObject___ID',
								flex:0,
								fieldLabel: "Reference Root Object",
								value:"",
								allowBlank: true,
								labelAlign: 'top',
								labelWidth: 100,
								labelStyle: 'font-weight:bold',
								disabled: true,
								listeners: {
									change: function(logEntry, newValue, oldValue, eOpts ){
										KPODictionaries.app.DictAttrChange = true;
										Ext.getCmp('ReferenceRootObject___ID').clearInvalid();
									}
								}
							} ]
						}, {
							xtype: 'combobox',
							id: 'AttrRefDictionaryId___ID',
							flex:0,
							fieldLabel: dictsTr.AttrRefDictionaryXLATEMsg,
							store: KPODictionaries.app.dictsStore,
							valueField:'ID',
							displayField:'DisplayName_' + CurrentLocale,
							queryMode:'local',
							allowBlank: false,
							labelAlign: 'top',
							labelWidth: 100,
							disabled: true,
							labelStyle: 'font-weight:bold',
							listeners:{
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.DictAttrChange = true;
									Ext.getCmp('AttrRefDictionaryId___ID').clearInvalid();
								}
							}
						}, {
							xtype: 'combobox',
							flex:0,
							id: 'DateFormat___ID',
							fieldLabel: dictsTr.DateFormatXLATEMsg,
							labelAlign: 'top',
							labelWidth: 100,
							disabled: true,
							store: this.DateFormats
						}
					],
					bbar:[ {
						xtype: 'button',
						icon: imgModPrefix +'/img/iconsave.png',
						id: "CreateSelectedAttribute_ID",
						text: dictsTr.CreateXLATEMsg,
						tooltip: dictsTr.CreateXLATEMsg,
						handler: function() {
							KPODictionaries.app.mainController.addAttributeToStorageDictd();
						}
					}, {
						xtype: 'button',
						icon: imgModPrefix +'/img/iconcancel.png',
						text: dictsTr.CloseXLATEMsg,
						tooltip: dictsTr.CloseXLATEMsg,
						handler: function() {
							KPODictionaries.app.CreateNewAttrWindow.close();
						}
					}, {
						xtype: 'button',
						icon: imgModPrefix +'/img/iconsave.png',
						id: "ChangeSelectedAttribute_ID",
						text: dictsTr.ChangeXLATEMsg,
						tooltip: dictsTr.ChangeXLATEMsg,
						handler: function() {
							var sm = Ext.getCmp('AttrsGrid___ID').getSelectionModel();
							KPODictionaries.app.rowEditing.cancelEdit();
							KPODictionaries.app.dictAttrStore.remove(sm.getSelection());
							if ( KPODictionaries.app.dictAttrStore.getCount() > 0 ) {
								sm.select(0);
							}
							KPODictionaries.app.mainController.addAttributeToStorageDictd();
						}
					} ],
					listeners: {
						
						beforeclose:function(win) {
							if( KPODictionaries.app.DictAttrChange ) {
								if(win.closeMe) {
									win.closeMe = false;
									return true;
								}
								MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.CloseWindowXLATEMsg, function(btn) {
									if('yes' === btn) {
										win.closeMe = true;
										win.close();
									}
								})
								return false;
							} else return true;
						
						},
						show: function() {
							Ext.getCmp( 'InternalAttrName___ID' ).isValid();
							KPODictionaries.app.DictAttrChange = false;
							Ext.getCmp( 'AttrIsAPrimaryKey___ID').setDisabled( true );
							Ext.getCmp( 'AttrRefDictionaryId___ID').setDisabled( true );
							Ext.getCmp( 'AttrRefSubtypeId___ID').setDisabled( true );
							Ext.getCmp( 'ReferenceRootObject___ID').setDisabled( true );
							Ext.getCmp( 'DateFormat___ID').setDisabled( true );
						},
						close: function() {
							
							var i = 0;
							for ( i = 0; i < LocalesList.length; i++ ){
								Ext.getCmp( "AttributeNameID_" + LocalesList[i]).setValue('');
							}
							Ext.getCmp( "AttrType___ID" ).setValue('String');
							Ext.getCmp( "InternalAttrName___ID" ).setValue('Attr_');
							Ext.getCmp( "AttrDysplayOrder___ID" ).setValue( 0 );
							Ext.getCmp( "AttrIsFiltering___ID" ).setValue( true );
							Ext.getCmp( "AttrIsShowInTable___ID" ).setValue( true );
							Ext.getCmp( "AttrIsShowInChoice___ID" ).setValue( true );
							Ext.getCmp( "AttrIsShowInAttribute___ID" ).setValue( true );
							Ext.getCmp( "AttrIsShowInFacet___ID" ).setValue( true );
							Ext.getCmp( "AttrIsOrdering___ID" ).setValue( true );
							Ext.getCmp( "AttrIsAPrimaryKey___ID" ).setValue( false );
							Ext.getCmp( "AttrRefSubtypeId___ID" ).setValue( null );
							Ext.getCmp( 'ReferenceRootObject___ID').setValue( null );
							Ext.getCmp( "AttrRefDictionaryId___ID" ).setValue( null );
							Ext.getCmp( "DateFormat___ID" ).setValue( null );
						}
					 }
				} ),
				EditDictionaryWindow : Ext.create('widget.window',{
					title: dictsTr.DataOfDictionaryXLATEMsg,
					icon: imgModPrefix +'/img/dict.gif', // Use a URL in the icon config
					tooltip: dictsTr.DataOfDictionaryXLATEMsg,
					autoHeight: true,
					autoScroll: true,
					maximizable: false,
					bodyCls:'red',
					bodyPadding:'0px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width: 1200,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					items: KPODictionaries.app.EditDictionaryAttrsGrid,
					bbar:[{	
						text: dictsTr.CloseXLATEMsg,
						icon: imgModPrefix +'/img/iconcancel.png',
						tooltip: dictsTr.CloseXLATEMsg,
						handler : function() {
							
							KPODictionaries.app.EditDictionaryWindow.close();
						}
					}],
					listeners: {
						beforeclose:function(win) {
							if( KPODictionaries.app.EditAttrsChange ) {
								if(win.closeMe) {
									win.closeMe = false;
									return true;
								}
								MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.CloseWindowXLATEMsg, function(btn) {
									if('yes' === btn) {
										win.closeMe = true;
										win.close();
									}
								})
								return false;
							} else {
								return true;
							}
						},
						show:function(){
							KPODictionaries.app.EditAttrsChange = false;
							KPODictionaries.app.editDictAttrStore.load();
						},
						close: function() {
						
						}
					}
				} ),
				dictList : Ext.create('Ext.grid.Panel', {
					width: 315,
					region:'west',
					collapsible: true,
					icon: imgModPrefix +'/img/rims_db.gif', // Use a URL in the icon config
					closeAction: 'hide',
					split: true,
					title: dictsTr.DictionariesListDataXLATEMsg,
					tooltip: dictsTr.DictionariesListDataXLATEMsg,
					bodyStyle: 'background-color:white',
					store: KPODictionaries.app.dictsStore,
					rootVisible:false,
					border: 1,
					animate:false,
					animCollapse:false,
					enableAnimations: false,
					hideHeaders: true,
					columns: [{
						xtype:'actioncolumn',
						width:20,
						items: [{
							icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
							handler: function(grid, rowIndex, colIndex) {
								var record = grid.getStore().getAt(rowIndex);
								KPODictionaries.app.currentDictionaryStore.currentPage = 1;
								KPODictionaries.app.mainController.showDictionaryDetails( record );
							}
						}]
					},{
						text	 : 'Name',
						dataIndex: 'DisplayName_' + CurrentLocale,
						flex: 1
					}],		
					bbar: [
						{	height : 30,
							width : 1,
							disabled: true
						}, '->', {
							text	: 'Actions',
							iconCls	: 'actionIcon',
							id		: 'DictionaryActionsButton',
							hidden	: !KPODictionaries.app.isAdmin,
							menu : {
								items: [
									{	text: dictsTr.CreateNewDataXLATEMsg, //Create new
										tooltip: dictsTr.CreateNewDataXLATEMsg,
										icon: imgModPrefix +'/img/add.gif',
										handler : function (){
											
											KPODictionaries.app.CreateNewAttrWindow.dictIsCreated = false;
											KPODictionaries.app.mainController.createNewDictionary();
										}
									}, {	text: dictsTr.DleteDataXLATEMsg, //Delete
										tooltip: dictsTr.DleteDataXLATEMsg,
										icon: imgModPrefix +'/img/delete.gif',
										handler : function (){
											KPODictionaries.app.mainController.deleteCurrentDictionary();
										}
									}, {	text: dictsTr.EditDictDataXLATEMsg, //EditDictStructureXLATEMsg,
										icon: imgModPrefix +'/img/edit.gif',
										handler: function (){
											
											KPODictionaries.app.CreateNewAttrWindow.dictIsCreated = true;
											var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
											if ( selectedRow.length > 0 ){
												
												//var DictID = selectedRow[0].data.ID,
												//	DictTableName = selectedRow[0].data.TableName;
													
												KPODictionaries.app.mainDictsStore.getProxy().extraParams = {
													secondaryDictionaryID : KPODictionaries.app.currentDictExtraParams.currentDictionaryID
												};
												return Promise.resolve( KPODictionaries.app.mainDictsStore.load() )
												.then( function( res ) {
													KPODictionaries.app.mainController.editCurrentDictionaryStructure( KPODictionaries.app.currentDictExtraParams.currentDictionaryID );
												} )
												.caught( function( err ){
													Ext.Msg.alert( dictsTr.WarninXLATEMsg, err.message );
												} )
											} else {
												
												Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
											}
										}
									}, {	text: "Export to File",
										tooltip: "Export to File",
										iconCls: 'exportIcon',
										handler : function (){
											var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
											if ( selectedRow.length > 0 ){
												
												KPODictionaries.app.mainDictsStore.getProxy().extraParams = {
													secondaryDictionaryID : KPODictionaries.app.currentDictExtraParams.currentDictionaryID
												};
												return KPODictionaries.app.exportImportController.exportDictionaryToFile( KPODictionaries.app.currentDictExtraParams.currentDictionaryID );
											} else {
												
												Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
											}
										}
									}, {	text: "Import from File",
										tooltip: "Import from File",
										iconCls: 'importIcon',
										handler : function (){
											KPODictionaries.app.exportImportController.importDictionaryToFile();
										}
									}
								]
							},
							handler : function() {
							}
						}
						/*{	text: dictsTr.editXLATEMsg, //Edit
							tooltip: dictsTr.editXLATEMsg,
							icon: imgModPrefix +'/img/edit.gif',
							arrowAlign: 'right',
							menu	  : EditDictContextMenu
						}*/
					],
					listeners: {
						itemclick: function( dv, record, item, index, e ) {
							KPODictionaries.app.currentDictionaryStore.currentPage = 1;
							KPODictionaries.app.mainController.showDictionaryDetails( record );
						}
					}
				} ),
				CreateWin : Ext.create('widget.window',{
					title: dictsTr.CreateNewDictionaryXLATEMsg,
					icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
					tooltip: dictsTr.CreateNewDictionaryXLATEMsg,
					autoHeight: true,
					autoScroll: false,
					maximizable: true,
					bodyCls:'red',
					bodyPadding:'0px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: true,
					draggable: true,
					closable: true,
					modal: true,
					headerPosition: 'top',
					items: [],
					bbar: [ {
						text: dictsTr.CreateXLATEMsg, //Create
						icon: imgModPrefix + '/img/iconsave.png',
						tooltip : dictsTr.CreateXLATEMsg,
						handler : function() {
							KPODictionaries.app.mainController.MakeNewDictionary();
						}
					},{
						text: dictsTr.CloseXLATEMsg, //Cancel
						icon: imgModPrefix + '/img/iconcancel.png',
						tooltip: dictsTr.CloseXLATEMsg,
						handler: function() {
							KPODictionaries.app.CreateWin.close();
						}
					} ],
					listeners: {
						beforeclose:function(win) {
							if( KPODictionaries.app.DictChange ) {
								if(win.closeMe) {
									win.closeMe = false;
									return true;
								}
								MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.CloseWindowXLATEMsg, function( btn ) {
									if( 'yes' === btn ) {
										win.closeMe = true;
										win.close();
									}
								} )
								return false;
							} else {
								return true;
							}
						},
						show: function() {
							Ext.getCmp( "DictTableName___ID" ).isValid();
							KPODictionaries.app.DictChange = false;
						},
						close: function() {
							Ext.getCmp( "DictType___ID" ).setValue( 0 );
							try{
								for ( el in LocalesList ){
									Ext.getCmp( "DictionaryID_" + LocalesList[el] ).setValue( null );
									Ext.getCmp( "DictionaryDescrID_" + LocalesList[el] ).setValue( null );
								}
							} catch(e){
							}
							Ext.getCmp( "DictTableName___ID" ).setValue( "PMEDocsDictionary_" );
							Ext.getCmp( "AttrsGrid___ID" ).getStore().removeAll();
							this.remove( 'AddDictForm_ID', false );
						}
					 }
				} ),
				dictPanel : Ext.create('Ext.grid.Panel', {
					//width: 500,
					//flex: 1,
					region:'center',
					align: 'stretch',
					// icon: imgModPrefix +'/img/dict.gif',
					// title: dictsTr.DictionaryDataXLATEMsg,
					tooltip: dictsTr.DictionaryDataXLATEMsg,
					//activeTab: ActiveTabNumber ,   
					store: KPODictionaries.app.currentDictionaryStore,
					rootVisible:false,
					bodyStyle: 'background-color:white',
					border: 1,
					//minTabWidth: 150,
					//items: tabs,
					hideHeaders: false,
					scroll: true,
					columnLines: true,
					loadMask: true,
					columns: [{}],
					//plugins: [KPODictionaries.app.rowEditingData],
					viewConfig: {
						loadMask: {
							msg: dictsTr.LoadingDataXLATEMsg
						}
					},
					bbar: {
						overflowX: 'auto',
						scrollable: {
							direction: 'horizontal'
							//,indicators: false
							, directionLock: true
						},
						items:[{
							text: dictsTr.AddRecordDataXLATEMsg,
							id: 'AddRecordButton',
							hidden:true,
							icon: imgModPrefix +'/img/add_row.gif',
							tooltip: dictsTr.AddRecordDataXLATEMsg,
							handler : function() {
								var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
								if ( selectedRow.length > 0 ){
									
									var DictID = selectedRow[0].data.ID,
										DictTableName = selectedRow[0].data.TableName;
									KPODictionaries.app.mainController.editRecordToDictionary( DictID, DictTableName, 'add', undefined, undefined );	
								} else {
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
								}
							}
						},{	
							text: dictsTr.delRecordDataXLATEMsg,
							icon: imgModPrefix +'/img/delete.gif',
							id: 'DeleteRecordButton',
							hidden:true,
							tooltip: dictsTr.delRecordDataXLATEMsg,
							handler : function() {
								var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
								var selectedDictRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
								if ( selectedDictRow.length > 0 ){
									
									var DictID = selectedRow[0].data.ID,
										DictTableName = selectedDictRow[0].data.TableName;
									var selectedDictRecordRow = KPODictionaries.app.dictPanel.getSelectionModel().getSelection();
									if ( selectedDictRecordRow.length > 0 ) {
										MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.DeleteCurrentDictionaryOfDictionaryXLATEMsg, function(btn){
											if(btn === 'yes'){
												KPODictionaries.app.mainController.doRequest( {
													func		: "kpodictionaries.DeleteRecordOfDictionary",
													"RecordID"	: selectedDictRecordRow[0].data[ KPODictionaries.app.currentPrimaryKey ],
													"DictTableName"	: DictTableName,
													"PrimaryKeyname"	: KPODictionaries.app.currentPrimaryKey
												} )
												.then( function( data ) {
													Ext.Msg.show({
													   title:dictsTr.WarninXLATEMsg,
													   msg:  "<div style='height:50px;'>"+dictsTr.DictionaryOfRecordDeleteSuccessXLATEMsg+"</div>",
													   buttons: Ext.Msg.OK
													});
													KPODictionaries.app.currentDictionaryStore.load();
												} )
												.caught( function( err ) {
													Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message  );
												} );
											}else{
												//some code
											}
										});
									} else {
										Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictRowIsNotSelectXLATEMsg );
									}
								} else {
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
								}
							}
						},{	
							text: dictsTr.editlRecordDataXLATEMsg,
							icon: imgModPrefix +'/img/edit.gif',
							id: 'ModifyRecordButton',
							hidden:true,
							tooltip: dictsTr.editlRecordDataXLATEMsg,
							handler : function() {
								var selectedDictRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
								if ( selectedDictRow.length > 0 ){
									
									var DictID = selectedDictRow[0].data.ID,
										DictTableName = selectedDictRow[0].data.TableName;
									var selectedDictRecordRow = KPODictionaries.app.dictPanel.getSelectionModel().getSelection();
									if ( selectedDictRecordRow.length > 0 ){
										KPODictionaries.app.mainController.editRecordToDictionary( DictID, DictTableName, 'update', KPODictionaries.app.currentPrimaryKey, selectedDictRecordRow[0].data[ KPODictionaries.app.currentPrimaryKey ], selectedDictRecordRow );	
									} else {
										Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictRowIsNotSelectXLATEMsg );
									}
								} else {
									
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
								}
							}
						},"->",{
							xtype: 'pagingtoolbar',
							id: 'DetailsPagingTBID',
							store: KPODictionaries.app.currentDictionaryStore,
							displayMsg:  "<b style='color:blue;'>" + dictsTr.recordsFromToAllXLATEMsg +'</b>',
							beforePageText: dictsTr.pageXLATEMsg,
							afterPageText : dictsTr.ofXLATEMsg,
							emptyMsg: "<b style='color:#FF7755;'>" + dictsTr.notRecordsXLATEMsg +'</b>',
							displayInfo: true
						}]},
						listeners: {
							itemdblclick: function(dv, record, item, index, e) {
								
								var selectedDictRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
								var DictID = selectedDictRow[0].data.ID,
									DictTableName = selectedDictRow[0].data.TableName;
								var selectedDictRecordRow = KPODictionaries.app.dictPanel.getSelectionModel().getSelection();
								if ( selectedDictRecordRow.length > 0 ) {
									KPODictionaries.app.mainController.editRecordToDictionary( DictID, DictTableName, 'view', KPODictionaries.app.currentPrimaryKey, selectedDictRecordRow[0].data[ KPODictionaries.app.currentPrimaryKey ], selectedDictRecordRow );
								}
							}
						}
					}
				),
				EditDictContextMenu : new Ext.menu.Menu({
					items: [{
						text: dictsTr.EditDictDataXLATEMsg,
						icon: imgModPrefix +'/img/edit.gif',
						handler : function () {
							var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
							if ( selectedRow.length > 0 ){
								var DictID = selectedRow[0].data.ID;
									//,DictTableName = selectedRow[0].data.TableName;
								editCurrentDictionary( DictID );
							} else {
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
							}
						}
					}, {
						text: dictsTr.EditDictStructureXLATEMsg,
						icon: imgModPrefix +'/img/edit.gif',
						handler: function (){
							
							KPODictionaries.app.CreateNewAttrWindow.dictIsCreated = true;
							var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
							if ( selectedRow.length > 0 ) {
								var DictID = selectedRow[0].data.ID;
									//,DictTableName = selectedRow[0].data.TableName;
								KPODictionaries.app.mainController.editCurrentDictionaryStructure( DictID );
							} else {
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictIsNotSelectXLATEMsg );
							}
						}
					} ]
				} ),
				EditDictionaryAttrsGrid : Ext.create('Ext.grid.Panel', {
					margin:0,
					border:0,
					id:'EditDictionaryDetailsGridID',
					title: dictsTr.NewDictionaryAttrsXLATEMsg,
					height: 200,
					bodyStyle: 'background-color:white',
					store: KPODictionaries.app.editDictAttrStore,
					plugins: [KPODictionaries.app.rowEditingAttrs],
					columns: [ {
						header: dictsTr.InternalAttrNameXLATEMsg,
						dataIndex: 'InternalAttrName',
						width: 160
					},{
						header: dictsTr.Name_XLATEMsg,
						dataIndex: 'AttrName_' + CurrentLocale,
						width: 160,
						flex: 1
					},{
						header: dictsTr.TypeXLATEMsg,
						dataIndex: 'AttrType',
						width: 40,
						flex:1
					},{
						header: dictsTr.AttrDisplayOrderXLATEMsg,
						dataIndex: 'DisplayOrder',
						width: 100,
						flex:1,
						editor: {
							xtype: 'numberfield',
							id:'DisplayOrderEditId',
							allowBlank: false,
							minValue: 0,
							maxValue: 150000,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ) {
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.AttrIsRequiredXLATEMsg,
						xtype: 'checkcolumn',
						dataIndex: 'IsRequired',
						width: 100,
						flex:1,
						listeners: { beforecheckchange: function () { return false; } },
						editor: {
							xtype: 'checkboxfield',
							id:'IsRequiredEditId',
							allowBlank: false,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.AttrIsFilteringXLATEMsg,
						dataIndex: 'IsFiltering',
						xtype: 'checkcolumn',
						width: 100,
						flex:1,
						listeners: { beforecheckchange: function () { return false; } },
						editor: {
							xtype: 'checkboxfield',
							id:'IsFilteringEditId',
							allowBlank: false,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.IsShowInTableXLATEMsg,
						dataIndex: 'IsShowInTable',
						xtype: 'checkcolumn',
						width: 90,
						flex:1,
						listeners: { beforecheckchange: function () { return false; } },
						editor: {
							xtype: 'checkboxfield',
							id:'IsShowInTableEditId',
							allowBlank: false,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.IsShowInChoiceXLATEMsg,
						dataIndex: 'IsShowInChoice',
						xtype: 'checkcolumn',
						width: 90,
						flex:1,
						listeners: { beforecheckchange: function () { return false; } },
						editor: {
							xtype: 'checkboxfield',
							id:'IsShowInChoiceEditId',
							allowBlank: false,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.IsShowInAttributeXLATEMsg,
						dataIndex: 'IsShowInAttribute',
						xtype: 'checkcolumn',
						width: 90,
						flex:1,
						listeners: { beforecheckchange: function () { return false; } },
						editor: {
							xtype: 'checkboxfield',
							id:'IsShowInAttributeEditId',
							allowBlank: false,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.DisplayTypeXLATEMsg,
						dataIndex: 'AttrDisplayType',
						width: 80,
						editor:{
							xtype: 'combo',
							id:'AttrDisplayTypeEditId',
							store: new Ext.data.ArrayStore({
								id: 0,
								fields:	[
									'Id',
									'Text'
								],
								data: KPODictionaries.app.attrDisplayTypesData
							}),
							mode: 'local',
							selectOnFocus: true,
							triggerAction: 'all',
							valueField:'Id',
							displayField:'Text',
							queryMode:'local',
							value: 'String',
							allowBlank: false,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.ValuesDividerXLATEMsg,
						dataIndex: 'AttrValuesDivider',
						width: 50,
						editor:{
							xtype: 'textfield',
							id:'AttrValuesDividerEditId',
							//maskRe: /^[A-Za-z0-9_].*$/,
							/*validator:function (value) {
								if (value.length<0 || value.length>16){
										
									var str = dictsTr.RequireLengthStringXLATEMsg
									return  str.format( str, 1, 16 );
								}
								else return true;
							}*/
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.IsOrderingXLATEMsg,
						dataIndex: 'IsOrdering',
						xtype: 'checkcolumn',
						width: 70,
						flex:1,
						listeners: { beforecheckchange: function () { return false; } },
						editor: {
							xtype: 'checkboxfield',
							id:'IsOrderingEditId',
							allowBlank: false,
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.refDictIdXLATEMsg,
						dataIndex: 'refDictId',
						//xtype: 'combobox',
						width: 100,
						flex:1,
						listeners: { show: function () { KPODictionaries.app.DictsEditStore.reload(); } },
						editor: {
							xtype: 'combobox',
							allowBlank: true,
							store: KPODictionaries.app.DictsEditStore,
							id:'EditrefDictId',
							valueField:'ID',
							displayField:'DisplayName_' + CurrentLocale,
							listeners: {
								select: function(combo, records, index ){
									
								},
								change: function(logEntry, newValue, oldValue, eOpts ){
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					}, {
						header: dictsTr.refSubtypeIdXLATEMsg,
						dataIndex: 'refSubtypeId',
						//xtype: 'combobox',
						width: 100,
						flex:1,
						editor: {
							xtype: 'combobox',
							allowBlank: true,
							id:'EditRefSubtypeId',
							store: KPODictionaries.app.subTypeStore,
							tpl: '<tpl for="."><div class="x-boundlist-item" >{Img} {Name}</div></tpl>',
							displayTpl: Ext.create('Ext.XTemplate',
							'<tpl for=".">',
							'{Name}', //{Img}
							'</tpl>'
							),
							valueField:'ID',
							displayField:'Name',
							listeners: {
								change: function(logEntry, newValue, oldValue, eOpts ) {
									KPODictionaries.app.EditAttrsChange = true;
								}
							}
						}
					} ],
					listeners: {
						itemdblclick: function( dv, record, item, index, e ) {
						}
					}
				} ),
				
				SelectSecondatyDictWindow : Ext.create('widget.window',{
					title: "Select secondary dictionary",
					icon: imgModPrefix +'/img/dict.gif', // Use a URL in the icon config
					tooltip: "Select secondary dictionary",
					autoHeight: true,
					
					maximizable: false,
					bodyCls:'red',
					bodyPadding:'0px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width: 500,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					items: [ {
						xtype: 'grid',
						height: 300,
						autoScroll: true,
						bodyStyle: 'background-color:white',
						store: KPODictionaries.app.secondaryDictsStore,
						listeners:{
							select: function(record, value) {
								if( value && value.data && value.data.ID) {
									KPODictionaries.app.SelectSecondatyDictWindow.close();
									var primaryDictionaryID  = KPODictionaries.app.currentDictExtraParams.currentDictionaryID,
										secondaryDictionaryID = value.data.ID,
										primaryRecordID = KPODictionaries.app.SelectSecondatyDictWindow.recordID;
									KPODictionaries.app.mainController.showSecondaryDataWindow( primaryDictionaryID, secondaryDictionaryID, primaryRecordID );
								} else {
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, "Wrong data of record." );
								}
							}
						},
						multiSelect: false,
						singleSelect:true,
						selModel: Ext.create('Ext.selection.CheckboxModel', {
							injectCheckbox: 'last',
							mode: 'Single',
							checkOnly: true,
							showHeaderCheckbox: false }),
						columns:[ {
							header: dictsTr.NameNewDictionaryXLATEMsg, //Secondary dictionary attribute ID
							dataIndex: 'ID',
							
							flex: 1,
							renderer : function (value) {
								var record = KPODictionaries.app.secondaryDictsStore.findRecord("ID",value);
								if( record ){
									return record.data[ 'Name' ]
								}
								return null
							}
						} ]
					} ],
					listeners: {
						beforeclose:function( win ) {
							KPODictionaries.app.secondaryDictsStore.removeAll();
						}
					}
				} )
			} );
			setTimeout( function(){
				KPODictionaries.app.mainController._init();
			})
		}
	} );
} );