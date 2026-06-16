Ext.onReady(function() {
	Ext.namespace('Hl');

	Hl.OSHSCheckbox = Ext.extend(Ext.selection.CheckboxModel, {
		/**
		* Initializes the component.
		*/
		initComponent: function() {
			//this.items = new Ext.DataView({
			//...
			//});
			Hl.GridCheckbox.superclass.initComponent.call(this, arguments);
		},
		getHeaderConfig: function() {
			var me = this,
				showCheck = me.showHeaderCheckbox !== false;

			return {
				isCheckerHd: showCheck,
				text : me.text,
				width: me.headerWidth,
				sortable: false,
				draggable: false,
				resizable: false,
				hideable: false,
				menuDisabled: true,
				dataIndex: '',
				cls: showCheck ? Ext.baseCSSPrefix + 'column-header-checkbox ' : '',
				renderer: Ext.Function.bind(me.renderer, me),
				editRenderer: me.editRenderer || me.renderEmpty,
				locked: me.hasLockedHeader()
			};
		}
	});
});
