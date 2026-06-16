var UserOfGroupSelect = (function () {
	 // constructor
	UserOfGroupSelect = function ( _url, _fieldPrefix, _group ) {

		var store = Ext.create('Ext.data.Store', {
			proxy: {
				type: 'ajax',
				method:'POST',
				timeout: 100000,
				extraParams: {
					'func'  : "pawdattributes.getDataForAttrUserOfGroup",
					'group'	: _group,
					'query'  : ''
				},
				url : _url,
				reader: {
					type: 'json',
					root: 'data'
				}
			},
			fields: ['id', 'text']
		});
		
		var combo = Ext.create( 'Ext.form.ComboBox', {
			store: store,
			id: _fieldPrefix + '_searchField',
			width: 330,
			minChars: 2,
			queryDelay: 250,
			queryMode: 'remote',
			displayField: 'text',
			valueField: 'id',
			listeners: {
				select: function(combo, records, eOpts) {
					var el = document.getElementById( _fieldPrefix + '_ID');
					if (el) el.value = records[0].data.id;
					el = document.getElementById( _fieldPrefix + '_Name');
					if (el) el.value = records[0].data.text;
				},
				change: function(combo, value) {
					if (!value) {
						var el = document.getElementById( _fieldPrefix + '_ID');
						if (el) el.value = '';
						el = document.getElementById( _fieldPrefix + '_Name');
						if (el) el.value = '';
					}
				}
			},
			renderTo: _fieldPrefix + '_attrSearchUserBlock'
		});
	};
	
	// prototype
	UserOfGroupSelect.prototype = {
		  constructor: UserOfGroupSelect
	};
	// return module
	return UserOfGroupSelect;
})();

