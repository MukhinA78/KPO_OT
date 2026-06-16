Ext.define('KPODictionaries.store.permissionsStore', {
	extend: 'Ext.data.Store',
	model: 'KPODictionaries.model.permissionsModel',
	remoteSort: true,
	proxy: {
		type: 'ajax',
		url: urlPrefix + '?func=kpodictionaries.GetPermisionsForRecord',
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