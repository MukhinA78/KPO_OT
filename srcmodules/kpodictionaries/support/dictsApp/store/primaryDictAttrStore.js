Ext.define('KPODictionaries.store.primaryDictAttrStore', {
	extend: 'Ext.data.Store',
	// destroy the store if the grid is destroyed
	autoDestroy: true,
	autoLoad : false,
	model: 'KPODictionaries.model.dictAttrsModel',
	dataIndex:"ID",
	proxy: {
		type: 'ajax', //Get data from server using Ajax
		url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryAttrs', //Define server side request handler that return data
		reader: {
			type: 'json',
			totalProperty: 'totalCount',
			root: 'DicrionaryAttrsData'
		}
	},
	listeners: {
		load: function(store){
			
		}
	}
});