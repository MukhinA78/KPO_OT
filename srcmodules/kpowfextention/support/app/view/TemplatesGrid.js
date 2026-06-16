Ext.define('C.view.TemplatesGrid', {
    extend: 'Ext.grid.Panel',
    alias: 'widget.templatesgrid',
    store: 'TemplatesStore',
	title : SelectTemplatePanelTitle,
    //width: 400,
    selType: 'cellmodel',
	emptyText : GridEmptyText,
    hideHeaders : true,
    columns: [
        {

            sortable: false,
            hideable: false,
            flex: 1,
            dataIndex: 'Attr_Remark',
            renderer: function(value) {
                return Ext.String.format('<div style="white-space: normal !important">{0}</div>', value);//padding: 1px 0 0 1px;
            }
        }
    ]
});