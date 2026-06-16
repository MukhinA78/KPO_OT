Ext.define('KPODictionaries.store.andOrStoreModel', {
	extend: 'Ext.data.Model',
	fields: ['ID', 'Name']
});

Ext.define('KPODictionaries.store.andOrStore', {
	extend: 'Ext.data.Store',
	model: 'KPODictionaries.store.andOrStoreModel',
	proxy: {
		type: 'memory'
	},
	data:[{
			"ID":"",
			"Name":"..."
		}, {
			"ID":"OR",
			"Name":"OR"
		}, {
			"ID":"AND",
			"Name":"AND"
		}
	]
});