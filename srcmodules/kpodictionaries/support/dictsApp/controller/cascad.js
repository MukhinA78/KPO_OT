Ext.define( 'KPODictionaries.controller.cascad', {
	extend: 'Ext.app.Controller',
	
	init: function() {
		
	},
	
	_init : function(){
		
	},
	
	showLinkedCascadData : function( dictID, recordID ) {
		KPODictionaries.app.mainController.loadMaskShow( KPODictionaries.app.dictPanel );
		return this.getPrimaryDictsData( dictID, recordID )
		.then( function( data ) {
			if( !data.ok ) {
				throw new Error( data.errMsg );
			}
			KPODictionaries.app.mainController.loadMaskClose();
			KPODictionaries.app.secondaryDictsStore.add( data.data );
			KPODictionaries.app.SelectSecondatyDictWindow.recordID = data.recordID;
			KPODictionaries.app.SelectSecondatyDictWindow.show();
			return true;
		} )
		.caught( function( err ) {
			KPODictionaries.app.mainController.loadMaskClose();
			Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message  );
		} );
		
	},
	
	getCascadeSQL: function( primaryDictionaryID, secondaryDictionaryID, primaryRecordID ) {
		return KPODictionaries.app.mainController.doRequest( {
			func	: "kpodictionaries.GetCascadeSQL",
			"primaryDictionaryID"	: primaryDictionaryID,
			"secondaryDictionaryID"	: secondaryDictionaryID,
			"primaryRecordID": primaryRecordID
		} )
		.then( function( data ) {
			return data;
		} )
	},
	
	getPrimaryDictsData : function( dictID, recordID ) {
		return KPODictionaries.app.mainController.doRequest( {
			func	: "kpodictionaries.getSecondaryDictsData",
			"primaryDictID"	: dictID,
			"recordID": recordID
		} )
		.then( function( data ) {
			return data;
		} )
	}
} );