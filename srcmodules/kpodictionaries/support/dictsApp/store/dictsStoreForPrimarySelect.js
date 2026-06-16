Ext.define('KPODictionaries.store.dictsStoreForPrimarySelect', {
	extend: 'Ext.data.Store',
	model: 'KPODictionaries.model.dictsModel',
	remoteSort: true,
	proxy: {
		type: 'ajax',
		url: urlPrefix + '?func=kpodictionaries.GetDictionaries',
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