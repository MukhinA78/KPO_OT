Ext.onReady(function () {
    Ext.namespace('Hl');

    Hl.GridCheckbox = Ext.extend(Ext.selection.CheckboxModel, {
        /**
        * Initializes the component.
        */
        initComponent: function () {            
            Hl.GridCheckbox.superclass.initComponent.call(this, arguments);
        },
        renderer: function (value, metaData, record, rowIndex, colIndex, store, view) {
            var baseCSSPrefix = Ext.baseCSSPrefix;
            if (record.data.chbox == 'true') {				
                metaData.tdCls = baseCSSPrefix + 'grid-cell-special' + baseCSSPrefix + 'grid-cell-row-checker';
                return '<div class="' + baseCSSPrefix + 'grid-row-checker test">&#160;</div>';				             
            } else {               
				return null;   
            }
        }
    });
});