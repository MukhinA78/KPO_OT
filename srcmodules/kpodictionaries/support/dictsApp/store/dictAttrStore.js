Ext.define('KPODictionaries.store.dictAttrStore', {
	extend: 'Ext.data.Store',
	// destroy the store if the grid is destroyed
	autoDestroy: true,
	model: 'KPODictionaries.model.dictAttrsModel',
	proxy: {
		type: 'memory'
	},
	sorters: [ {
		property: 'AttrName',
		direction: 'DESC'
	} ],
	listeners:{
		add: function( store, record, index ) {
			DictChange = true;
		}
	}
} );