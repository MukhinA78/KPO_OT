var SqlPopUp = ( function () {
	
	// constructor
	SqlPopUp = function ( fieldPrefix, settings, messages ) {
		
		var	_fieldPrefix = fieldPrefix;
		var _settingsData = settings;
		var _messages = messages;
		var selected = null;
		
		var getTemplatesValues = function( filter ){
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: settings.urlPrefix,
				data: {
					"func"	:	"pawdattributes.getPopUpSqlData",
					"sqlQuery": settings.sqlQuery,
					"filter": (filter)?filter:""
				}
			} ) )
			.then( function( res ){
				if( res.ok && res.data.length > 0 ) {
					return res;
				} else {
					if( !res.ok ) {
						throw new Error( settings.attrName + " attribute:" + res.errMsg );
					} else {
						return null;
					}
				}
			} )
		};
		var getTemplatesViewData = function( filter ){
			return getTemplatesValues( filter )
			.then( function( data ) {
				var templateDiv = $( "#" +_fieldPrefix + "_searchAttrPopUp" );
				if( data ) {
					var _dataLiveSearchTemplate = Handlebars.compile( $( "#" + _fieldPrefix + "_dataLiveSearchTemplate").html() );
					var i, tableData = [];
					for(i = 0; i<data.data.length; i++){
						tableData.push({"value":data.data[i][data.columnKey]})
					}
					templateDiv.html("");
					templateDiv.append( _dataLiveSearchTemplate( tableData ) );
				} else {
					templateDiv.html("&nbsp;...");
				}
				return true
			} )
			.caught( function( err ) {
				if( console ) {
					console.log( "Error: " + err.message );
				}
			})
		};
		var that = this;
		this.ctrlEvent = {};
		this.ctrlEvent[_fieldPrefix] = false;
		$(document).on( "blur", "#" + _fieldPrefix + "_searchAttrView", function ( e ) {
			setTimeout( function() { 
				//if( !this.ctrlEvent[_fieldPrefix] ) {
					var pos 	= $( e.target ).position();
					var h		= $( e.target ).height(),
						val		= $( e.target ).val();
					//if( val.length >= 0 ) {
						//var valEl = $( "#" +_fieldPrefix + "_searchAttr" );
						//if( !valEl.val() ) {
						//	$( e.target ).val( "" );
						//}
						$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "top" : ( pos.top + h + 7).toString() + "px", "left" : pos.left.toString() + "px", "display" : "none" } );
					//}
				//} else {
				//	this.ctrlEvent[_fieldPrefix] = false;
				//}
			}, 200 );
			
		});
		$(document).on( "click keyup", "#" + _fieldPrefix + "_searchAttrViewButton", function ( e ) {
			$( "#" + _fieldPrefix + "_searchAttrView" ).click();
			$( "#" + _fieldPrefix + "_searchAttrView" ).focus();
		} );
		$(document).on( "click keyup", "#" + _fieldPrefix + "_searchAttrView", function ( e ) {
			var pos = $(e.target).offset();
			var h		=	$( e.target ).height(),
				val 	=	$( e.target ).val();
			$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "width":"" + ( $( e.target ).width() ).toString() + "px" } );
			if( val.length >= 0 ) {
				if (_settingsData.ManualEntryAllowed) {
					$( "#" +_fieldPrefix ).val( val );
				}
				return getTemplatesViewData( encodeURIComponent( val ) )
				.finally( function() {
					$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "top": ( pos.top + h + 7 ).toString() + "px", "left": pos.left.toString() + "px", "display" : "block" } );
					if( e.type == "keyup" ) {
						var tablerows = $( "." +_fieldPrefix + "_row" );
						$( "#" +_fieldPrefix + "_searchAttr" ).val( "" );
						switch( e.keyCode ){
							case 40: //down
								if( selected != undefined ) {
									if( selected < tablerows.length-1 && 
										selected >= 0 ){
										selected++;
									}
								} else {
									selected = 0;
								}
							break;
							case 38: //up
								if( selected != undefined ) {
									if( selected > 0 ) {
										selected--;
									}
								} else {
									selected = 0;
								}
							break;
							case 37: //left
								if( selected != undefined ) {
									var 	id		=	$( tablerows[selected] ).data( "id" ),
											name	=	$( tablerows[selected] ).data( "name" );
									
									$( "#" +_fieldPrefix + "_searchAttr" ).val( id );
									$( "#" +_fieldPrefix + "_searchAttrView" ).val( name );
									$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "display" : "none" } );
									$( "#" +_fieldPrefix + "_searchAttrPopUp" ).html( "" );
									selected = undefined;
									this.ctrlEvent[_fieldPrefix] = true;
								}
							break;
							case 39: //right
								if( selected != undefined ) {
									var 	id		=	$( tablerows[selected] ).data( "id" ),
											name	=	$( tablerows[selected] ).data( "name" );
									
									$( "#" +_fieldPrefix + "_searchAttr" ).val( id );
									$( "#" +_fieldPrefix + "_searchAttrView" ).val( name );
									$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "display" : "none" } );
									$( "#" +_fieldPrefix + "_searchAttrPopUp" ).html( "" );
									selected = undefined;
									this.ctrlEvent[_fieldPrefix] = true;
								}
							break;
							case 13: //enter
								if( selected != undefined ) {
									var 	id		=	$( tablerows[selected] ).data( "id" ),
											name	=	$( tablerows[selected] ).data( "name" );
									
									$( "#" +_fieldPrefix + "_searchAttr" ).val( id );
									$( "#" +_fieldPrefix ).val( id );
									$( "#" +_fieldPrefix + "_searchAttrView" ).val( name );
									$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "display" : "none" } );
									$( "#" +_fieldPrefix + "_searchAttrPopUp" ).html( "" );
									selected = undefined;
									this.ctrlEvent[_fieldPrefix] = true;
								}
							break;
						}
						$( tablerows[selected] ).css( { "background-color" : "#00AAEE" } );
					}
				} )
			}
		});		
		$(document).on( "click", "." + _fieldPrefix + "_row", function ( e ) {
			var id		=	$( e.currentTarget ).data( "id" ),
				name	=	$( e.currentTarget ).data( "name" );
			$( "#" +_fieldPrefix + "_searchAttr" ).val( id );
			$( "#" +_fieldPrefix ).val( id );
			$( "#" +_fieldPrefix + "_searchAttrView" ).val( name );
			$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "display" : "none" } );
			$( "#" +_fieldPrefix + "_searchAttrPopUp" ).html( "" );
			selected = undefined;
			that.ctrlEvent[_fieldPrefix] = true;
		} );
		$(document).on( "click", "#" + _fieldPrefix + "_clearDictAttr", function ( e ) {
			var id		=	$( e.currentTarget ).data( "id" ),
				name	=	$( e.currentTarget ).data( "name" );
			$( "#" +_fieldPrefix + "_searchAttr" ).val( null );
			$( "#" +_fieldPrefix ).val( null );
			$( "#" +_fieldPrefix + "_searchAttrView" ).val( null );
			$( "#" +_fieldPrefix + "_searchAttrPopUp" ).css( { "display" : "none" } );
			$( "#" +_fieldPrefix + "_searchAttrPopUp" ).html( "" );
			selecte = undefined;
		} );
		$(function(){
			$(":text").attr("autocomplete", "off");
		});
	};

	// prototype
	SqlPopUp.prototype = {
		constructor: SqlPopUp
	};
	// return module
	return SqlPopUp;
})();