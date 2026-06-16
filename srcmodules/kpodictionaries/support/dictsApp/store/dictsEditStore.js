Ext.define('KPODictionaries.store.dictsEditStore', {
	extend: 'Ext.data.Store',
	// destroy the store if the grid is destroye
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
	autoLoad: false,
	listeners:{
		load: function( store ){
			
		}
	}
});