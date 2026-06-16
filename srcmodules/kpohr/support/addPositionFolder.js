Ext.onReady(function () {

	function applySearchFilter() {
		var value = Ext.getCmp('nameSearchFilter').getValue();
		store.clearFilter(true);
		store.filter([{ 'property': 'Name', 'value': value }]);
	}	
		
	Ext.define('Position', {
		extend: 'Ext.data.Model',
		fields: [
			{ name: 'ID', type: 'int' },
			{ name: 'Name', type: 'string' }
		]
	});	
	
	var store = Ext.create('Ext.data.Store', {
		model: 'Position',
		//autoLoad: true,
		autoLoad: false,
		remoteSort: false,
		remoteFilter: true,
		pageSize: 10,
		proxy: {
			type: 'ajax',
			url: urlPrefix + '?func=kpohr.GetPositionCandidates',
			reader: {
				type: 'json',
				root: 'data',
				totalProperty: 'totalCount'
			}
		}
	});	
	
	var grid = Ext.create('Ext.grid.Panel', {
		store: store,
		columns: [
			{ header: 'Id', dataIndex: 'ID', hidden: true },
			{ header: 'Position', dataIndex: 'Name', flex: 1 }
		],
		selModel: {
			checkOnly: false,
			injectCheckbox: 'last',
			mode: 'SIMPLE'
		},
		selType: 'checkboxmodel',
		renderTo: 'grid',
		width: 600,
		bbar: new Ext.PagingToolbar({
			store: store,
			pageSize: 10,
			displayInfo: true,
			emptyMsg: "No records to display"
		}),
		pageSize: 10,
		autoHeight: true,
		//title: '',

		tbar: new Ext.toolbar.Toolbar({
			items: [
				{
					xtype: 'textfield',
					id: 'nameSearchFilter',
					emptyText: 'Search by name',
					width: 250,
					listeners: {
						specialkey: function (f, e) {
							if (e.getKey() == e.ENTER) {
								applySearchFilter();
							}
						}
					}
				},
				{
					xtype: 'button',
					text: 'Find',
					handler: function () {
						applySearchFilter();
					}
				},
				{ xtype: 'tbfill' },
				{
					xtype: 'button',
					text: 'Create',
					handler: function () {
						Ext.Msg.confirm('Creation', 'Are you sure you want to add selected position(s)?', function (btn) {
							if (btn === 'yes')
							{
								var myMask = new Ext.LoadMask({
									msg	: 'Please wait...',
									target : grid
								});
								myMask.show();
								
								var processed = 0;
								var errFolders = "";
								var selection = grid.getSelectionModel().getSelection();
								if (selection.length) {
									Ext.each(selection, function (item, index) {
										$.ajax({
											url: urlPrefix + '?func=kpohr.CreateJobDescriptionFolder',
											dataType: 'json',
											data: {
												Id: item.data.ID,
												Name: item.data.Name
											},
											success: function(result) {
												if (result.ok){
												}
												else {
													errFolders += item.data.Name + ';';
												}
												
												processed++;
												if (processed == selection.length){
													if (errFolders != ""){
														Ext.Msg.alert('Error!', 'Could not create the following folders: ' + errFolders);
													}else{
														Ext.Msg.alert('Success!', 'All folders have been created.');
													}
													
													myMask.hide();
													grid.getStore().reload();
													grid.getView().refresh();
													
												}
											},
											error: function(result) {
												errFolders += item.data.Name + ';';
												
												processed++;
												if (processed == selection.length){
													if (errFolders != ""){
														Ext.Msg.alert('Error!', 'Could not create the following folders: ' + errFolders);
													}else{
														Ext.Msg.alert('Success!', 'All folders have been created.');
													}
													
													myMask.hide();
													grid.getStore().reload();
													grid.getView().refresh();
												}
											}
										});
									});
								}
								else {
									Ext.Msg.alert('Error', 'Please select position(s).');
								} 
							}
						});
					} 
				}
			]
		})
	});

	grid.getStore().load({
		params: {
			start: 0,
			limit: 10
		}
	});

});