Ext.define('app.store.EmailTemplates', {
	extend	: 'Ext.data.Store',
	model	: 'app.model.EmailTemplate',
	autoLoad: true,
	
	proxy: {
		type: 'ajax',
		url: '?func=ssemailsupport.GetEmailTemplates',
		extraParams: { limit:30 },
		reader: {
			type: 'json',
			totalProperty: 'totalCount',
			root: 'data',
			successProperty: 'success'
		}
	},
	listeners: {
		load: function(store) {
		}
	}
});