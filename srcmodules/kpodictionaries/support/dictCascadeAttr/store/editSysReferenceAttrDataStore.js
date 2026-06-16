Ext.define('KPODictionariesCascadeAttr.store.editSysReferenceAttrDataStore', {
	extend: 'Ext.data.Store',
	pageSize: 25,
	//autoLoad : true,
	remoteSort: true,
	model: 'KPODictionariesCascadeAttr.model.editSysReferenceAttrDataModel', //Reference to data model for grid
	constructor: function( fieldPrefix, dictId, noShowInAttr, scope ) {
		this.dictId = dictId;
		this.fieldPrefix = fieldPrefix;
		this.scope = scope;
		this.proxy = {
			type: 'ajax', //Get data from server using Ajax
			extraParams: {
				currentDictionaryID: dictId,
				IsAttribute: ( noShowInAttr )?1:0
			},
			url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryData',
			reader: {
				type: 'json',
				totalProperty: 'totalCount',
				root: 'DicrionaryGridData' //Root struct in JSON responce
			}
		}
		this.callParent(arguments);
	},
	listeners:{
		load: function(store){
			var EditDictSysRefAttrPanel =  Ext.getCmp("DictionaryDetailsGridID");
			var json = store.getProxy().getReader().jsonData;
			this.model.prototype.fields.removeAll();
			this.scope.SelectedDictStrureData = json;
			if( json != undefined && json.currentPrimaryKey != undefined ) {
				currentSysAttrPrimaryKey = json.currentPrimaryKey;
			}
			if( json != undefined && json.columnData != undefined ){
				
				var ColumnsData = json.columnData;
				// DictionaryDetailsGridID 
				EditDictSysRefAttrPanel.reconfigure( null, ColumnsData );
			}
			
			if( json != undefined && json.DicrionaryGridData != undefined ) {
				if( json.DicrionaryGridData.length > 0 ) {
					var k = 0;
					var keys = new Array();
					for( k = 0; k <  json.columnData.length; k++ ) {
						keys.push( json.columnData[k].dataIndex );
					}
					for( k = 0; k <  keys.length; k++ ){
						this.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
					}
				}
				EditDictSysRefAttrPanel.store.loadData( json.DicrionaryGridData );
			}
			EditDictSysRefAttrPanel.getView().refresh();
		}
	}
} )