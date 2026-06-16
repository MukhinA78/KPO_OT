
function getDictsFields(){
	var i = 0;
	
	var locationFieldsList = new Array();
	locationFieldsList.push( 'TableName' );
	locationFieldsList.push( 'DictType' );
	for ( i = 0; i < LocalesList.length; i++ ) {
		locationFieldsList.push( 'Description_' + LocalesList[i] );
		locationFieldsList.push( 'DisplayName_' + LocalesList[i] );
	}
	locationFieldsList.push( 'ID' );
	return locationFieldsList;
}
Ext.define('KPODictionaries.model.dictsModel', {
	extend: 'Ext.data.Model',
	fields: getDictsFields()
});