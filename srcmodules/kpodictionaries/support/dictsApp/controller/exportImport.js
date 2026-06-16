Ext.define('KPODictionaries.controller.exportImport', {
	extend: 'Ext.app.Controller',
	init: function() {
		
	},
	_init : function(){
		
	},
	doRequest : function ( params, type ){
		return KPODictionaries.app.mainController.doRequest( params, type )
	},
	loadMaskShow : function( _target ){ 
		KPODictionaries.app.loadMask = new Ext.LoadMask({
			msg	: 'Please wait...',
			target	: _target
		});
		KPODictionaries.app.loadMask.show();
	},
	loadMaskClose : function() {
		if( KPODictionaries.app.loadMask ) {
			KPODictionaries.app.loadMask.hide();
			delete KPODictionaries.app.loadMask;
		}
	},
	exportDictionaryToFile : function( dictID ) {
		window.open(
			urlPrefix + "?func=kpodictionaries.exportDictionaryToFile&DictID="+dictID,
			'_blank'
		);
	},
	importDictionaryToFile : function() {
		console.log( "importDictionaryToFile");
		var importDialog = Ext.create('widget.window',{
			title: 'Import Dictionary Dialog',
			width: 400,
			height:100,
			resizable: false,
			draggable: true,
			closable: true,
			renderTo: Ext.getBody(),
			items: [{
				xtype: 'form',
				bodyStyle:'padding:5px 5px 0',
				items: [ {
					xtype: 'filefield',
					name: 'document',
					fieldLabel: 'Select File',
					width: 360,
					msgTarget: 'side',
					allowBlank: false,
					listeners:{
						afterrender:function(cmp){
							cmp.fileInputEl.set( {
								accept:'application/xml' // or w/e type
							} );
						}
					}
				} ],
				buttons: [ {
					text: 'Upload Dictionary Import File',
					handler: function(){
						var form = this.up('form').getForm();
						if (form.isValid()) {
							form.submit( {
								url: urlPrefix,
								params :{func:"kpodictionaries.importDictionaryFromFile"},
								method : 'post',
								waitMsg: 'Uploading...',
								success: function(form, action) {
									Ext.Msg.alert('', 'Dictionary successfully created!');
									importDialog.close();
									delete importDialog;
								},
								failure: function(form, action) {
									Ext.Msg.alert ('prompt information', 'Uploading Error: ' + action.result.errMsg );
									importDialog.close();
									delete importDialog;
								}
							} );
						}
					}
				} ]
			} ]
			
		} ).show();
	}
});