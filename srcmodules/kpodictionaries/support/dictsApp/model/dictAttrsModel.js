var dictAttrsModelGetFields = function(){
	var i = 0;
	var locationFieldsList  = new Array();
	for ( i = 0; i < LocalesList.length; i++ ) {
		
		locationFieldsList.push( 'AttrName_' + LocalesList[i] );
	}
	locationFieldsList.push( 'InternalAttrName' );
	locationFieldsList.push( 'AttrType' );
	locationFieldsList.push( 'AttributeID' );
	locationFieldsList.push( 'DictId' );
	locationFieldsList.push( { name: 'DisplayOrder', type: 'int' } );
	locationFieldsList.push( { name: 'SortOrder', type: 'int' } );
	locationFieldsList.push( { name: 'IsRequired', type: 'bool' } );
	locationFieldsList.push( { name: 'IsFiltering', type: 'bool' } );
	locationFieldsList.push( { name: 'IsShowInTable', type: 'bool' } );
	locationFieldsList.push( { name: 'IsShowInChoice', type: 'bool' } );
	locationFieldsList.push( { name: 'IsShowInAttribute', type: 'bool' } );
	locationFieldsList.push( { name: 'IsShowInFacet', type: 'bool' } );
	locationFieldsList.push( { name: 'AttrDisplayType', type: 'int' } );
	locationFieldsList.push( 'AttrValuesDivider' );
	locationFieldsList.push( { name: 'IsOrdering', type: 'bool' } );
	locationFieldsList.push( { name: 'IsAPrimaryKey', type: 'bool' } );
	locationFieldsList.push( 'refDictId' );
	locationFieldsList.push('refSubtypeId' );
	locationFieldsList.push('refRootObj' );
	locationFieldsList.push('DateFormat' );
	return locationFieldsList;
};

Ext.define('KPODictionaries.model.dictAttrsModel', {
	extend: 'Ext.data.Model',
	fields:  dictAttrsModelGetFields()
});