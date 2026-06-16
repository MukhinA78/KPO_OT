var TableSelect = (function () {
	
	// constructor
	TableSelect = function ( fieldPrefix, settings, messages, url ) {
		var	_fieldPrefix = fieldPrefix;
		var _dataTemplate;
		var	_urlPrefix = url;
		var _settingsData = settings; 
		var _messagesData = messages; 
		var searchFilters = function( e, el ) {
			$( "#" + _fieldPrefix +"_popup_block_footer_error").html( "" );
			var filterField = $( "#" + _fieldPrefix +"_filterField").val();		
			var filterContent = $( "#" + _fieldPrefix +"_filterContent").val();
			if( filterField && filterField != '...' ) {
				$( "#" + _fieldPrefix +"_fade_modal_load").css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
				var data;
				if(  filterContent  ){
					data = {
						"func"			:	"pawdattributes.getDataForAttrTableSelect",
						"query"			:	_settingsData.sqlStr,
						"filterField"	:	filterField,
						"filterContent"	:	filterContent
					};
				} else {
					data = {
						"func"			:	"pawdattributes.getDataForAttrTableSelect",
						"query"			:	_settingsData.sqlStr
					};
				}
				return Promise.resolve( $.ajax({
					type: "POST",				
					url: _urlPrefix,
					data: data
				}) )
				.then( function( res ){
					if( res.ok ){
						$( "#" + _fieldPrefix +"_popup_block_page_content").html("");
						_makeResult( res );
					} else {
						$( "#" + _fieldPrefix +"_popup_block_page_content").html("");
						throw new Error( ( res.errMsg ) ? res.errMsg : "Undefined error, incorrect response data format" );
					}						
				} )
				.finally( function() {
					$( "#" + _fieldPrefix +"_fade_modal_load").css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
				} )
				.caught( function( err ) {
					$( "#" + _fieldPrefix +"_popup_block_footer_error").html( err.message );
				})
			} else {
				$( "#" + _fieldPrefix +"_popup_block_footer_error").html( "Data for search was not filling." );
			}
		};
		var clearFilters = function( e, el ) {
			$( "#" + _fieldPrefix +"_popup_block_footer_error").html( "" );
			$( "#" + _fieldPrefix +"_fade_modal_load").css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
			return Promise.resolve( $.ajax( {
				type: "POST",				
				url: _urlPrefix,
				data: {
					"func"			:	"pawdattributes.getDataForAttrTableSelect",
					"query"			:	_settingsData.sqlStr
				}
			} ) )
			.then( function( res ){
				if( res.ok ){
					$( "#" + _fieldPrefix +"_popup_block_page_content").html("");
					$( "#" + _fieldPrefix +"_filterContent").val("");
					$( "#" + _fieldPrefix +"_filterField").val(null);
					_makeResult( res );
				} else {
					throw new Error( ( res.errMsg ) ? res.errMsg : "Undefined error, incorrect response data format" );
				}						
			} )
			.caught( function( err ) {
				$( "#" + _fieldPrefix +"_popup_block_footer_error").html( err.message );
			} )
			.finally( function() {
				$( "#" + _fieldPrefix +"_fade_modal_load").css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			} )
		};
		var _makeResult = function( res ) {
			var keys = _.keys( res.data[0] );
			var header = [];
			var odd = true;
			var valuesData = [];
			for ( var i = 0; i<keys.length; i++ ){
				header.push( {
					"viewFieldName": keys[i],
					"fieldName":keys[i]
				} );
			}
			_.forEach( res.data, function( item ) {
				var buf1 =[], selectedValue = "";
				
				for ( var i = 0; i<keys.length; i++ ){
					var a = keys[i];
					var el = {};
					el['paramName'] = a;
					el['viewParamName'] = a;//obj.viewFieldName;
					if ( _settingsData.horizonalOrientation ) {
						el['val'] = item[a];
					} else {
						el['val'] = function(){
							var ret = "";
							for ( var j = 0; j<keys.length; j++ ){
								var b = keys[j];
								if( keys.length > 1 && j > 0 ) {
									ret += " / ";
								}
								ret += item[b];
							}
							return ret;
						}
					}
					el['selectedValue']=el['val'];
					selectedValue = el['val'];
					buf1.push(el);
				}
				if( odd ){
					odd = false;
				} else {
					odd = true;
				}
				valuesData.push( {"value":{"data":buf1 }, "selectedValue":selectedValue, "odd": odd } );
			});
			if( valuesData.length > 0 ) {
				$( "#" + _fieldPrefix +"_popup_block_page_content").append( _dataTemplate( {"header": header, "data": valuesData } ) );
			} else {
				throw new Error( _messagesData.NoViewDataXLATEMsg );
			}
		}
		var _getAttrDataTable = function() {
			try{
				$( "#" + _fieldPrefix +"_popup_block_page_content").html( "" );
				$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
				$( "#" + _fieldPrefix +"_popup_block_footer_error").html( "" );
				if( !_settingsData.sqlStr ){
					throw new Error( ( _messagesData.QueryNotAssignedXLATEMsg ) ? _messagesData.QueryNotAssignedXLATEMsg : "Undefined error" );
				}
				// do SAP request
				$( "#" + _fieldPrefix +"_fade_modal_load").css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
				return Promise.resolve( $.ajax({
					type: "POST",
					url: _urlPrefix,
					data: {
						"func"	:	"pawdattributes.getDataForAttrTableSelect",
						"query"	:	_settingsData.sqlStr
					}
				}) )
				.then( function( res ){
					if( res.ok ){
						var keys = _.keys( res.data[0] );
						var pKeys = [];
						_.forEach( keys, function( k ) {
							pKeys.push({"name": k});
						} );
						var _searchTemplate = Handlebars.compile( $( "#" + _fieldPrefix + "_searchHeaderTemplate" ).html() );
						$( "#" + _fieldPrefix +"_searchHeader").html('');
						$( "#" + _fieldPrefix +"_searchHeader").append( _searchTemplate( {"data": pKeys } ) );
						
						return _makeResult( res );
					} else {
						throw new Error( ( res.errMsg ) ? res.errMsg : "Undefined error, incorrect response data format" );
					}
				} )
				.caught( function( err ) {
					$( "#" + _fieldPrefix +"_popup_block_footer_error").html( err.message );
				} )
				.finally( function() {
					$( "#" + _fieldPrefix +"_fade_modal_load").css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
				})
			} catch ( e ) {
				$( "#" + _fieldPrefix +"_popup_block_footer_error").html( e.message );
				$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
			}
		};
		
		_dataTemplate = Handlebars.compile( $( "#" + _fieldPrefix + "_dataTemplate").html() );
		$( "#" + _fieldPrefix + "_selectValueButton" ).on("click", function(){
			$( "#" + _fieldPrefix + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
			//$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'inline-block'});
			_getAttrDataTable();
		});
		$( "#" + _fieldPrefix + "_closeTopWindow" ).on("click", function(){
			$( "#" + _fieldPrefix + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
			$( "#" + _fieldPrefix +"_popup_block_page_content").html( "" );
		});
		$( "#" + _fieldPrefix + "_Clear" ).on("click", function(){
			$( "#" + _fieldPrefix + "_ID" ).val( null );
			$( "#" + _fieldPrefix + "_displayValue" ).html( "" );
			$( "#" + _fieldPrefix + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
			$( "#" + _fieldPrefix +"_popup_block_page_content").html( "" );
		});
		$( "#" + _fieldPrefix + "_popup_block_content").draggable({ handle:'.popup_block_header_text'});
		$( "#" + _fieldPrefix + "_popup_block_content" ).resizable({minHeight: 250,minWidth: 400});
		
		$(document).on('keydown', '#'+ _fieldPrefix + '_filterContent', function ( e, el ) {
			switch ( e.keyCode ) {
				case 13:
					$( "#" + _fieldPrefix + "_searchFilters" ).click();
					return false
				break
				default:
					return true
				break
			}
		});
		$(document).on('click', '#'+ _fieldPrefix + '_searchFilters', function ( e, el ) {
			searchFilters( e, el );
		});
		$(document).on('click', '#'+ _fieldPrefix + '_clearFilters', function ( e, el ) {
			clearFilters( e, el );
		});
		$(document).on('resize', '#'+ _fieldPrefix + '_popup_block_content', function ( e, el ) {
			$( "#" + _fieldPrefix +"_popup_block_page_content").height( el.size.height - 90 - 10 );
		});
		$(document).on('click', '.tableValuesItem', function () {
			var val = $(this).data("value");
			val = ( val ) ? val.substring( 1 ) : val;
			var pref = $(this).data("prefix");
			if( pref ) {
				val = String( val);
				$( "#" + pref + "_ID" ).val( val );
				$( "#" + pref + "_displayValue" ).html( val );
				$( "#" + pref + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
				$( "#" + pref + "_popup_block_page_loading" ).css({'display' : 'none'});
				$( "#" + pref +"_popup_block_page_content").html( "" );
			}
		});
	};

	// prototype
	TableSelect.prototype = {
		constructor: TableSelect
	};
	// return module
	return TableSelect;
})();