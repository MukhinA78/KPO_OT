Ext.define('KPODictionaries.store.subTypesModel', {
	extend: 'Ext.data.Model',
	fields: ['Img','Name', 'ID']
});

Ext.define('KPODictionaries.store.subTypeStore', {
	extend: 'Ext.data.Store',
	model: 'KPODictionaries.store.subTypesModel',
	remoteSort: true,
	proxy: {
		type: 'ajax',
		url: urlPrefix + '?func=kpodictionaries.GetSubtypes',
		reader: {
			type: 'json',
			root: 'data'
		}
	},
	autoLoad: true,
	listeners:{
		load: function(store){
		
		}
	}
});