Ext.define('app.model.EmailTemplate', {
	extend: 'Ext.data.Model',
	idProperty:'ID',
	fields: [
		{ name: 'ID', type: 'int', defaultValue: 0 },
		{ name: 'TemplateID', type: 'string', validators: [{type: 'presence'}] },
		{ name: 'Name', type: 'string' },
		{ name: 'Subject', type: 'string' },
		{ name: 'Message', type: 'string' }
	]
});