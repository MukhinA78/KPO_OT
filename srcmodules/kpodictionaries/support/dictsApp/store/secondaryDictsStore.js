Ext.define('KPODictionaries.store.secondaryDictsStore', {
	extend: 'Ext.data.Store',
	model: 'KPODictionaries.model.secondaryDictsModel',
	proxy: {
		type: 'memory'
	},
	data:[]
});