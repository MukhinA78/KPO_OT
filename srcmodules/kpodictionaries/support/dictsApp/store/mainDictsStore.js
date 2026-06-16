Ext.define('KPODictionaries.store.mainDictsStore', {
	extend: 'Ext.data.Store',
	// destroy the store if the grid is destroyed	
	autoDestroy: true,
	model: 'KPODictionaries.model.mainDictsModel',
	proxy: {
		type: 'ajax', //Get data from server using Ajax
		url : urlPrefix + '?func=kpodictionaries.GetCurrentMainDicts',
		reader: {
			type: 'json',
			totalProperty: 'totalCount',
			root: 'GridData' //Root struct in JSON responce
		}
	},
	sorters: [{
		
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