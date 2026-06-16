Ext.onReady(function() {
	Ext.namespace('Hl');
	
	Ext.define('Hl.grid.property.HeaderContainer', {
		nameWidth: 115,
		nameText : 'Наименование',
		valueText : 'Значение',
		dateFormat : 'd.m.Y H:i', // H:i',
		extend: 'Ext.grid.header.Container',
		//alternateClassName: 'Ext.grid.PropertyColumnModel'
		nameWidth: 115,
		trueText: 'true',
		falseText: 'false',
		//resizable: true,
		nameColumnCls: Ext.baseCSSPrefix + 'grid-property-name',
		constructor : function(grid, store) {
			var me = this;
			
			me.grid = grid;
			me.store = store;
			me.callParent([{
				items: [{
					header: me.nameText,
					width: grid.nameColumnWidth || me.nameWidth,
					sortable: false,
					dataIndex: grid.nameField,
					renderer: Ext.Function.bind(me.renderProp, me),
					itemId: grid.nameField,
					menuDisabled :true,
					flex: 1,
					resizable: true,
					tdCls: me.nameColumnCls
				}, {
					header: me.valueText,
					renderer: Ext.Function.bind(me.renderCell, me),
					getEditor: Ext.Function.bind(me.getCellEditor, me),
					sortable: false,
					flex: 1,
					//fixed: true,
					resizable: true,
					dataIndex: grid.valueField,
					itemId: grid.valueField,
					menuDisabled: true
				}]
			}]);
		},
    
		getCellEditor: function(record){
			return this.grid.getCellEditor(record, this);
			//return false;
		},

		
		
		renderProp : function(v) {
			return this.getPropertyName(v);
		},

		
		
		renderCell : function(val, meta, rec) {
			
			var me = this,
				renderer = me.grid.customRenderers[rec.get(me.grid.nameField)],
				result = val;
//console.log(me.grid.customRenderers, rec.get(me.grid.nameField))
			if (renderer) {
				return renderer.apply(me, arguments);
			}
			
			
			if (Ext.isDate(val) && rec.get('type') == 'Date') {
				result = me.renderDate(val, me.dateFormat);
			} else if (Ext.isDate(val) && rec.get('type') == 'TimeDate') { 
				result = me.renderDate(val, me.dateFormat);
				//console.log(val, me.dateFormat)
			} else if (Ext.isBoolean(val)) {
				result = me.renderBool(val);
			}
			return decodeURIComponent(result);
		},

		
		renderDate : Ext.util.Format.date,

		
		renderBool : function(bVal) {
			return this[bVal ? 'trueText' : 'falseText'];
		},

		
		
		getPropertyName : function(name) {
			var pn = this.grid.propertyNames;
			return pn && pn[name] ? pn[name] : name;
		}
	});
	
	
	
});