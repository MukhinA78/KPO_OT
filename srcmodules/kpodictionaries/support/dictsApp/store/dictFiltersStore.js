Ext.define('KPODictionaries.store.dictFiltersStore', {
	extend: 'Ext.data.Store',
	// destroy the store if the grid is destroyed	
	autoDestroy: true,
	model: 'KPODictionaries.model.dictFiltersModel',
	proxy: {
		type: 'ajax', //Get data from server using Ajax
		extraParams: (KPODictionaries.app)?KPODictionaries.app.currentDictExtraParams:{},
		url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryFilters',
		reader: {
			type: 'json',
			totalProperty: 'totalCount',
			root: 'GridData' //Root struct in JSON responce
		}
	},
	sorters: [{
		property: 'Order',
		direction: 'DESC'
	}],
	listeners:{
		load: function( store ){
			//console.log("KPODictionaries.store.dictFiltersStore  loaded.");
		},
		add: function( store, record, index ) {
			DictChange = true;
		}
	}
});