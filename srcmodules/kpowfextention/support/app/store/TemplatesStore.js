Ext.define('C.store.TemplatesStore', {
    extend: 'Ext.data.Store',
    fields: ['Attr_Remark'],
    model: 'C.model.TemplateModel',
    autoLoad: true,
    proxy: {
		type: 'ajax',
		extraParams: {
			"groupID" : groupID
		},
		url : urlPrefix + '?func=kpodictionaries.GetDictionaryRemarkRecords',
		reader: {
			type: 'json',
			root: 'value',
			successProperty: 'OK'
		}
	}
});