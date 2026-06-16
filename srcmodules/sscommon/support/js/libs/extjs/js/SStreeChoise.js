Ext.define('SStreeChoiseModel', {
	extend: 'Ext.data.Model',
	fields: [
		{name: 'text', type: 'string'}
	]
});

function treeChoise(args){
/*  //пример:
	args = {
		func:"ssmultiupload.getTreeContainers",
		getParentFunc:"ssmultiupload.getParent"
		title: 'блаблабла',
		cbfunc: function(raw){ console.log(raw) },
		
	}
	*/
	if (!args){ return false }
	if (!args.func){ return false }

	
	//func, cbfunc, title
	var ContainersStore = Ext.create('Ext.data.TreeStore', { 
		proxy: {
			type: 'ajax',
			url: document.location.pathname,
			extraParams: {
				func:args.func //"ssmultiupload.getTreeContainers"
			}
		},
		root: {
				expanded: false,
				text:"ROOT",
				id:"ROOT"
		},
		model:'SStreeChoiseModel'
		
	});
	var selectedRaw = undefined
	
	
	var ContainersTree =  Ext.create('Ext.tree.Panel', {
		width:'100%',
		border:1,
		region:'center',
		store: ContainersStore,
		rootVisible:false,
		animate: false,
		hideHeaders : true,
		animCollapse:false,
		enableAnimations: false,
			//id:'treeAttr',
			//itemId:'treeAttr',
		viewConfig:{
			enableTextSelection :true
		},
		columns: [
			{
				xtype: 'treecolumn',
				text: 'Контейнер',
				sortable: true,
				hideable: false,
				//resizable: false,
				menuDisabled: false,
				dataIndex: 'text',
				flex: 1
			}
		],
		listeners:{
			itemdblclick: function(view, rec, item, index, eventObj) {	//Reload grid when changing container in navigation tree	
				selectedRaw = rec.raw
				dialog.close()
			},
			select: function(view, rec, item, index, eventObj) {	//Reload grid when changing container in navigation tree	
				
				rec.expand();
			}
		}
	})
	var dockedItems = []
	if (args.getParentFunc){ 
	
		var addressField = 
			Ext.create('Ext.form.field.Text',{
				fieldLabel:'Адрес',
				labelWidth:35,
				
				//width:'100%',
				flex:1,
				value:'ss'//(args.value)?args.value:'fsdfsdf'
			});
		
		var upButton = Ext.create('Ext.button.Button',{
			icon:'/img/webdoc/upalevel.gif',
			handler:function(){
				
				root = ContainersTree.getRootNode()
				
				
					Ext.Ajax.request({
					method: 'POST',
					params: {
						func: args.getParentFunc,
						node: root.raw.id
					},
					url: document.location.pathname,
					success: function(response){
					/*	if (!nomask) {
						
							Ext.getCmp('dragload').setLoading(false)
						}
						var records = store2.getProxy().getReader().read(response).records
						store2.tree.root.removeAll()
						store2.fillNode(store2.tree.root,records)
						*/
						console.log('1111',responseText)
					}
				});

				
				

			}
		});
		
		dockedItems = {
			xtype: 'toolbar',
			dock: 'top',
			items:  [
				addressField,
				upButton
			]
		}
	
	}
	
	var dialog = Ext.create('Ext.window.Window',{
		cls: 'SStreeChoiseDialog',
		width:400,
		height:300,
		title:args.title,
		maximizable:true,
		resizable: true,
		border: false,
		layout: 'fit',
		listeners: {
			beforeclose: function(panel, eOpts ){
			
				if (selectedRaw)
				if (args.cbfunc) args.cbfunc( selectedRaw )			
				
			},
			show:function(panel, eOpts ){
			
				ContainersTree.focus()
			}
		},
		items:ContainersTree,
		buttons:['->',{
				text: 'Выбрать',
				handler:function(){
					var sels =ContainersTree.getSelectionModel().getSelection()
					if (sels && sels.length>0){
						selectedRaw = sels[0].raw
					}
					dialog.close()
				}
			},{
				text: 'Отмена',
				handler:function(){
				
					selectedRaw = undefined;
					dialog.close()
				}
			},'->'
			],
		dockedItems: dockedItems
	});
	
	dialog.show()
	
}





