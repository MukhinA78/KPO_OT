Ext.define('KPODictionaries.store.conditionsModel', {
	extend: 'Ext.data.Model',
	fields: ['ID', 'Name']
});

Ext.define('KPODictionaries.store.conditionsStore', {
	extend: 'Ext.data.Store',
	model: 'KPODictionaries.store.conditionsModel',
	proxy: {
		type: 'memory'
	},
	data:[{
			"ID":"equal",
			"Name":"="
		}, {
			"ID":"noequal",
			"Name":"!="
		}, {
			"ID":"more",
			"Name":">"
		}, {
			"ID":"less",
			"Name":"<"
		}, {
			"ID":"moreOrEqual",
			"Name":">="
		}, {
			"ID":"lessOrEqual",
			"Name":"<="
		}, {
			"ID":"like",
			"Name":"like"
		}
	]
});