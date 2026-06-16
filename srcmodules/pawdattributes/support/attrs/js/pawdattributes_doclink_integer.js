if( !( 'switch' in Handlebars.helpers ) ) {
	Handlebars.registerHelper("switch", function(value, options) {
		this._switch_value_ = value;
		var html = options.fn(this); // Process the body of the switch block
		delete this._switch_value_;
		return html;
	});
};

if( !( 'case' in Handlebars.helpers ) ) {
	Handlebars.registerHelper("case", function(value, options) {
		if ( value == this._switch_value_ ) {
			return options.fn(this);
		};
	});
};

var DocLinkAttr = (function () {
	
	// constructor
	DocLinkAttr = function ( fieldPrefix, settings, messages, url ) {
		var	_fieldPrefix = fieldPrefix;
		var _settingsData = settings;
		var _messages = messages;
		var	ctrlEvent = {};
		var selected = {};
		var wPopUpWindow = null;
		var isShow = false;
		var that = this;
		var getSearchLinkedObjects = function( data ) {
			var dName = $( "#" + _fieldPrefix + "_searchAttrDocumentName" ).val();
			var nickName = $( "#" + _fieldPrefix +"_searchAttrNickName" ).val();
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: settings.urlPrefix,
				data: {
					"func"					:	"pawdattributes.getSearchLinkedObjects",
					"data"					:	data,
					"documentname"			:	( dName )?dName.trim():"",
					"nickname"				:	( nickName )?nickName.trim():"",
					"withVersions"			:	_settingsData.withVersions,
					"parentClassifications"	:	_settingsData.parentClassifications,
					"objID"					:	_settingsData.objID,
					"parentID"				:	_settingsData.parentID,
					"defaultParentID"		:	_settingsData.defaultParentID
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					_.forEach( res.data, function( el ) {
						el.Name = "(" + el.DataID.toString() + ") " + el.Name;
					} )
				}
				return res ;
			} )
		};
		
		var getDictionaryValues = function( dictId, query ){
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: settings.urlPrefix,
				data: {
					"func"	:	"kpodictionaries.getLiveSearchDataForAttribute",
					"currentDictionaryID": dictId,
					"dictionaryTableName": "",
					"query": query
				}
			} ) )
			.then( function( res ){
				if( res.ok && res.data.length > 0 ){
					return res.data
				} else {
					return null
				}
			} )
		};
		
		var getSearchData = function() {
			$( "#" + _fieldPrefix + "_inner_searchRelatedObjects" ).click();
		};
		
		var getAttrsOfCategory = function( catId ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: settings.urlPrefix,
				data: {
					"func"	:	"sscommon.getAttrsOfCategory",
					'CatID'	:	catId
				}
			} ) )
			.then( function( res ){
				if( res.OK ) {
					var attrsList = res.value;
					return attrsList;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		};
		
		var openEditWindow = function() {
			that.isShow = true; 
			$( "#" + _fieldPrefix + "_editWindow" ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
			$( "#" + _fieldPrefix + "_data_load" ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			var value = $( "#" + _fieldPrefix ).val();
			$( "#" + _fieldPrefix + "_EditField" ).val( value );
			var h = $( "#" + _fieldPrefix + "_selectSearchFieldDiv" ).height(),
			h2 =  $( "#" + _fieldPrefix + "_searchFieldContent" ).height();
			//$( "#" + _fieldPrefix + "_inner_searchRelatedObjects" ).css( { "height":"" + ( h2 ).toString() + "px" } );
			
			var w = $( "#" + _fieldPrefix + "_popup_block_page_content" ).width(),
				h1 = $( "#" + _fieldPrefix + "_popup_block_page_content" ).height();
			$( "#" + _fieldPrefix + "_resultDataContent" ).css( { "height":"" + ( h1 - h - 70 ).toString() + "px", "width":"" + ( w - 6 ).toString() + "px" } );
			//getSearchData();
		};
		
		var closeEditWindow = function() {
			that.isShow = false; 
			clearSearch();
			$( "#" + _fieldPrefix + "_editWindow" ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css( { "display" : "none" } );
			//$( "#" + _fieldPrefix +"_popup_block_page_content").html( "" );
		};
		
		$( "#" + _fieldPrefix + "_searchRelatedObjects" ).on( "click", function() {
			openEditWindow();
		} );
		
		$( "#" + _fieldPrefix + "_closeTopWindow" ).on("click", function(){
			closeEditWindow();
		});
		$( "#" + _fieldPrefix + "_selectSearchAttr" ).on( "change", function ( e ) {
			var el = $(this).find( ":selected" );
			if( el ) {
				var cat			= el.data( "category" ),
					attr		= el.data( "attribute" ),
					name		= el.data( "name" ),
					searchtype	= el.data( "searchtype" ),
					type		= el.data( "type" ),
					dictid		= el.data( "dictionaryid" ),
					defvalues	= el.data( "defvalues" );
				var searchAttrTemplate = Handlebars.compile( $( "#" + _fieldPrefix + "_searchAttrTemplate").html() );
				var data = { "attr": {
					"category": cat,
					"attribute": attr,
					"name": name,
					"defvalues": defvalues,
					"dictionaryid": dictid,
					"searchtype":searchtype,
					"type":type
				} };
				
				$( "#" + _fieldPrefix + "_resultDataContent" ).html( "" );
				switch ( type ) {
					case 630 || -7:
						var searchAttrTemplateDiv = $( "#"+ _fieldPrefix + "_searchAttrTemplateDiv" )
						searchAttrTemplateDiv.html("");
						searchAttrTemplateDiv.append( searchAttrTemplate( data ) );
						$( "#" +_fieldPrefix + "_searchAttrTemplateDiv").css( { "border-right": "0px solid darkgray" } );
						$(function() {
							$( "#" +_fieldPrefix + "_searchAttr_" + cat.toString() + "_" + attr.toString() ).datepicker( {
								numberOfMonths: 2,
								showButtonPanel: true,
								showAnim: "show",
								showOn: "both",
								dateFormat: 'dd/mm/yy',
								changeMonth:true,
								changeYear:true,
								buttonImage: _settingsData.imgPrefix + "datepicker.gif",
								buttonImageOnly: true,
								autoSize: true,
								monthNamesShort:_settingsData.monthNamesShort,
								monthNames:_settingsData.monthNames,
								dayNamesMin:_settingsData.dayNamesMin,
								dayNamesShort:_settingsData.dayNamesShort,
								dayNames:_settingsData.dayNames,
								prevText: _settingsData.prevText,
								nextText: _settingsData.nextText
							});
						});
					break;
					case 10:
						return getAttrsOfCategory( cat )
						.then( function( res ) {
							var _attr = _.find( res, { "ID" : attr } );
							if( _attr ) {
								data.attr["valueslist"] = _attr.ValidValues;
								var searchAttrTemplateDiv = $( "#" + _fieldPrefix + "_searchAttrTemplateDiv" );
								searchAttrTemplateDiv.html( "" );
								searchAttrTemplateDiv.append( searchAttrTemplate( data ) );
							}
						} )
						.catch( function( err ) {
							if( console ) {
								console.log( err.mesage );
							}
						} );
					break;
					case 616:
						return getAttrsOfCategory( cat )
						.then( function( res ) {
							var _attr = _.find( res, { "ID" : attr } );
							if( _attr ) {
								data.attr["valueslist"] = _attr.ValidValues;
								var searchAttrTemplateDiv = $( "#" + _fieldPrefix + "_searchAttrTemplateDiv" );
								searchAttrTemplateDiv.html( "" );
								searchAttrTemplateDiv.append( searchAttrTemplate( data ) );
							}
						} )
						.catch( function( err ) {
							if( console ) {
								console.log( err.mesage );
							}
						} );
					break;
					case 14:
						var searchAttrTemplateDiv = $( "#"+ _fieldPrefix + "_searchAttrTemplateDiv" )
						searchAttrTemplateDiv.html("");
						searchAttrTemplateDiv.append( searchAttrTemplate( data ) );
						$( "#" +_fieldPrefix + "_searchAttrTemplateDiv").css( { "border-right": "0px solid darkgray" } );
					break;
					case 615:
						var searchAttrTemplateDiv = $( "#"+ _fieldPrefix + "_searchAttrTemplateDiv" )
						searchAttrTemplateDiv.html("");
						if( _settingsData.objectAction == "wizard" ) {
							searchAttrTemplateDiv.append( "<form id='CreateForm1' name='CreateForm1'" +  searchAttrTemplate( data ) + "</form>" );
						} else {
							searchAttrTemplateDiv.append( searchAttrTemplate( data ) );
						}
						$( "#" +_fieldPrefix + "_searchAttrTemplateDiv").css( { "border-right": "0px solid darkgray" } );
					break;
					case 600:
						var searchAttrTemplateDiv = $( "#"+ _fieldPrefix + "_searchAttrTemplateDiv" )
						searchAttrTemplateDiv.html("");
						searchAttrTemplateDiv.append( searchAttrTemplate( data ) );
						$( "#" +_fieldPrefix + "_searchAttrTemplateDiv").css( { "border-right": "0px solid darkgray" } );
					break;
					default:
						var searchAttrTemplateDiv = $( "#"+ _fieldPrefix + "_searchAttrTemplateDiv" )
						searchAttrTemplateDiv.html("");
						searchAttrTemplateDiv.append( searchAttrTemplate( data ) );
						$( "#" +_fieldPrefix + "_searchAttrTemplateDiv").css( { "border-right": "1px solid darkgray" } );
					break;
				}
			}
		} )
		$( "#"+ _fieldPrefix + "_inner_searchRelatedObjects" ).on( "click", function ( e ) {
			var attrs = $( "." + _fieldPrefix + "_searchAttr" );
			var countFields = $( e.target ).data( "countfields" );
			var searchInputData = [];
			if( attrs ) {
				_.forEach( attrs, function( el ) {
					var cat		= $(el).data( "category" ), 
						attr	= $(el).data( "attribute" ), 
						val		= $(el).val(),
						type	= $(el).data( "type" ),
						orand		=	$(el).data( "orand" ),
						defvalues		=	$(el).data( "defvalues" ),
						showinsearch	=	$(el).data( "showinsearch"),
						requiredfield	=	$(el).data( "requiredfield");
					if( cat && attr ) {
						searchInputData.push( {
							"category": cat,
							"attribute":attr,
							"type":type,
							"value":val.trim(),
							"defvalues":defvalues,
							"showinsearch":showinsearch,
							"orand":orand,
							"requiredfield":requiredfield
						} );
					}
				} );
			}
			//if( countFields == searchInputData.length ){
			$( "#"+ _fieldPrefix + "_data_load" ).css( {"filter" : "alpha(opacity=80)" } ).fadeIn(1);
			var searchParam = JSON.stringify( searchInputData );
			return getSearchLinkedObjects( encodeURIComponent( searchParam ) )
			.then( function( data ) {
				if( data.ok ) {
					if( data.data.length >= 100 ){
						$( "#" + _fieldPrefix + "_error_footer_msg" ).html( _messages.excedHundred );
					} else {
						$( "#" + _fieldPrefix + "_error_footer_msg" ).html("");
					}
					var _dataResultTemplatelate = Handlebars.compile( $( "#" + _fieldPrefix + "_dataTemplate" ).html() );
					var tableResData = { "data": data.data };
					var contentRes = $( "#"+ _fieldPrefix + "_resultDataContent" );
					if( data.data.length > 0 ) {
						contentRes.html("");   
						contentRes.append( _dataResultTemplatelate( tableResData ) );
					} else {
						contentRes.html( "&nbsp; <div class='errorLinkAttrSearchContent'><div class='errorLinkAttrSearchContentMsg'><b style='color:red'>" + _messages.DocumentsAreNotFound + "</b></div></div>" );   
					}
				} else {
					throw new Error( data.errMsg );
				}
			} )
			.caught( function( err ) {
				$( "#" + _fieldPrefix + "_error_footer_msg" ).html(err.message);
				if( console ) {
					console.log( "Error. PAWD link attribute: ", err.message );
				}
			} )
			.finally( function() {
				$( "#" + _fieldPrefix + "_data_load" ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut(1);
			} )
			//} else {
			//	if( console ){
			//		console.log( _messages.noFillAllFields );
			//	}
			//}
		} );
		
		$(document).on( "click", "." + _fieldPrefix + "_selectUserDialog", function ( e ) {
			var cat		=	$( e.target ).data( "category" ), 
				attr	=	$( e.target ).data( "attribute" ),
				windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			if( document[_settingsData.formName] ) {
				var fm 
				if( _settingsData.objectAction == "wizard" ) {
					fm = "CreateForm1";
				} else {
					fm = _settingsData.formName 
				}
				wPopUpWindow = window.open( _settingsData.urlPrefix + "?func=user.SelectUserDlg&title=" + encodeURIComponent( _messages.selectUserXLATEMsg ) + 
					"&DisplayUserName&NoGroups=FALSE&NoGroupsSelectable=TRUE" + 
					"&formname=" + fm +
					"&fieldprefix=" + _fieldPrefix + "_" + cat.toString() + "_" + attr.toString() + "_searchByUser", 
					"", 
					"height=" + windowHeight + ",width=" + windowWidth + ",left=" + leftpos + ", top=" + toppos + ", resizable=yes, scrollbars=yes, menubar=no");
			} else {
				wPopUpWindow = window.open( _settingsData.urlPrefix + "?func=user.SelectUserDlg&title=" + _messages.selectUserXLATEMsg + 
						"&DisplayUserName&NoGroups=FALSE&NoGroupsSelectable=TRUE" + 
						"&formname=PainterForm" + 
						"&fieldprefix=" + _fieldPrefix + "_" + cat.toString() + "_" + attr.toString() + "_searchByUser", 
						"", 
						"height=" + windowHeight + ",width=" + windowWidth + ",left=" + leftpos + ", top=" + toppos + ", resizable=yes, scrollbars=yes, menubar=no");
			}
		} );
		
		$('#textFieldId').bind("mouseup", function() {
			var $input = $(this);
			var oldValue = $input.val();
			if (oldValue == "") {
				return;
			}
			setTimeout(function() {
				var newValue = $input.val();
				if (newValue == "") {
					$input.trigger("keyup");
				}
			}, 1);
		});
		
		var getDisplayedValue = function( defaultName, sourceNodeId, nodeId, categoryid, attributeid ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: settings.urlPrefix,
				data: {
					"func"	:	"pawdattributes.getDisplayedValueForDocLinkAttr",
					"defaultName"	:	defaultName,
					"sourceNodeId"	:	sourceNodeId,
					"nodeId"	:	nodeId,
					"categoryid"	:	categoryid,
					"attributeid"	:	attributeid,
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return res.data;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		};
		
		var getDictionaryViewData = function( cat, attr, dictId, val ) {
			return getDictionaryValues( dictId, val )
			.then( function( data ) {
				var templateDiv = $( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() );
				if( data ) {
					var _dataLiveSearchTemplate = Handlebars.compile( $( "#" + _fieldPrefix + "_dataLiveSearchTemplate").html() );
					_.forEach( data, function( el ) {
						el["category"] = cat;
						el["attribute"] = attr;
					} )
					var tableData = { "data": data };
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
		var clearSearch = function() {
			$( "#" + _fieldPrefix + "_searchAttrTemplateDiv" ).html(""); 
			$( "#" + _fieldPrefix + "_selectSearchAttr" ).val(null);
			$( "#" + _fieldPrefix + "_resultDataContent" ).html("");
		};
		$(document).on( "click", "#" + _fieldPrefix + "_clearSearch", function ( e ) {
			clearSearch();
		} );
		$(document).on( "keydown",  function ( e ) {
			var id = $( e.target ).prop("id"),
				cl = $( e.target ).prop("class");
			
			if( cl === _fieldPrefix + "_searchAttrDict" ){
				if( e.keyCode == 13 ) {
					var cat		=	$( e.target ).data( "category" ), 
						attr	=	$( e.target ).data( "attribute" );
					var tablerows = $( "." +_fieldPrefix + "_row" );
					if( selected[ cat.toString() + "_" + attr.toString()] != undefined ) {
						var 	id		=	$( tablerows[selected[ cat.toString() + "_" + attr.toString()]] ).data( "id" ),
								name	=	$( tablerows[selected[ cat.toString() + "_" + attr.toString()]] ).data( "name" );
						if(id && name){
							$( "#" +_fieldPrefix + "_searchAttr_" + cat.toString() + "_" + attr.toString() ).val( id );
							$( "#" +_fieldPrefix + "_searchAttrView_" + cat.toString() + "_" + attr.toString() ).val( name );
							$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).css( { "display" : "none" } );
							$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).html( "" );
							ctrlEvent[_fieldPrefix] = true;
						}
					}
					return false
				} else {
					
				}				
			} else {
				/* voropaevm 20180122
				if( cl === _fieldPrefix + "_searchAttr " + _fieldPrefix + "_searchField" && e.keyCode == 13){
					return false
				}
				*/
				// voropaevm 20180122
				if  (that.isShow && e.keyCode == 13){
					getSearchData();
					return false
				}
				
			}
			
		} );
		
		$(document).on( "click keyup", "." + _fieldPrefix + "_searchAttrDict", function ( e ) {
			if( e.keyCode !== 13 ) {
				var pos = $(e.target).position()
				var cat		=	$( e.target ).data( "category" ), 
					attr	=	$( e.target ).data( "attribute" ),
					dictId	=	$( e.target ).data( "dictionaryid" ),
					h		=	$( e.target ).height(),
					val 	=	$( e.target ).val();
				
				$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ) 
					.css( { "width":"" + ( $( e.target ).width() ).toString() + "px" } );
				if( val.length >= 0 ) {
					return getDictionaryViewData( cat, attr, dictId, val )
					.finally( function() {
						// set position poup window
						$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() )
								.css( { 
										//"top": ( pos.top + h + 7 ).toString() + "px", 
										"top": ( 126 ).toString() + "px",
										//"left": pos.left.toString() + "px",
										"left": 15 + "px",
										"display" : "block" } );
						if( e.type == "keyup" ) {
							var tablerows = $( "." +_fieldPrefix + "_row" );
							$( "#" +_fieldPrefix + "_searchAttr_" + cat.toString() + "_" + attr.toString() ).val( "" );
							switch( e.keyCode ){
								case 40: //down
									if( selected[ cat.toString() + "_" + attr.toString()] != undefined ) {
										if( selected[ cat.toString() + "_" + attr.toString() ] < tablerows.length-1 && 
											selected[ cat.toString() + "_" + attr.toString() ] >= 0 ){
											selected[ cat.toString() + "_" + attr.toString() ]++;
										}
									} else {
										selected[ cat.toString() + "_" + attr.toString()] = 0;
									}
								break;
								case 38: //up
									if( selected[ cat.toString() + "_" + attr.toString()] != undefined ) {
										if( selected[ cat.toString() + "_" + attr.toString()] > 0 ) {
											selected[ cat.toString() + "_" + attr.toString()]--;
										}
									} else {
										selected[ cat.toString() + "_" + attr.toString()] = 0;
									}
								break;
								case 37: //left
									if( selected[ cat.toString() + "_" + attr.toString()] != undefined ) {
										var 	id		=	$( tablerows[selected[ cat.toString() + "_" + attr.toString()]] ).data( "id" ),
												name	=	$( tablerows[selected[ cat.toString() + "_" + attr.toString()]] ).data( "name" );
										
										$( "#" +_fieldPrefix + "_searchAttr_" + cat.toString() + "_" + attr.toString() ).val( id );
										$( "#" +_fieldPrefix + "_searchAttrView_" + cat.toString() + "_" + attr.toString() ).val( name );
										$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).css( { "display" : "none" } );
										$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).html( "" );
										selected[ cat.toString() + "_" + attr.toString()] = undefined;
										ctrlEvent[_fieldPrefix] = true;
									}
								break;
								case 39: //right
									if( selected[ cat.toString() + "_" + attr.toString()] != undefined ) {
										var 	id		=	$( tablerows[selected[ cat.toString() + "_" + attr.toString()]] ).data( "id" ),
												name	=	$( tablerows[selected[ cat.toString() + "_" + attr.toString()]] ).data( "name" );
										
										$( "#" +_fieldPrefix + "_searchAttr_" + cat.toString() + "_" + attr.toString() ).val( id );
										$( "#" +_fieldPrefix + "_searchAttrView_" + cat.toString() + "_" + attr.toString() ).val( name );
										$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).css( { "display" : "none" } );
										$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).html( "" );
										selected[ cat.toString() + "_" + attr.toString()] = undefined;
										ctrlEvent[_fieldPrefix] = true;
									}
								break;
							}
							$( tablerows[selected[ cat.toString() + "_" + attr.toString()]] ).css( { "background-color" : "#00AAEE" } );
						}
					} )
				}
			}
		});		
		
		$(document).on( "click", function ( e ) {
			var className = $(e.target).attr( 'class' );
			if( !( className in [ _fieldPrefix + "_searchAttrDict", _fieldPrefix + "_innerSearchPopUp" ] ) ) {
				var sLine = $( "." + _fieldPrefix + "_searchAttrPopUp" ).css( { "display" : "none" } );
			}
		} );
		/*
		$(document).on( "blur", "." + _fieldPrefix + "_searchAttrDict", function ( e ) {
			setTimeout( function() { 
				if( !ctrlEvent[_fieldPrefix] ) {
					
					var pos 	= $( e.target ).position();
					var cat		= $( e.target ).data( "category" ), 
						attr	= $( e.target ).data( "attribute" ),
						h		= $( e.target ).height(),
						val		= $( e.target ).val();
					if( val.length >= 0 ) {
						var valEl = $( "#" +_fieldPrefix + "_searchAttr" + cat.toString() + "_" + attr.toString() );
						if( !valEl.val() ) {
							$( e.target ).val( "" );
						}
						$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).css( { "top" : ( pos.top + h + 7).toString() + "px", "left" : pos.left.toString() + "px", "display" : "none" } );
					}
				} else {
					ctrlEvent[_fieldPrefix] = false;
				}
			}, 200 );
		});
		*/
		$(document).on( "click", "." + _fieldPrefix + "_searchAttrPopUp", function ( e ) {
			ctrlEvent[_fieldPrefix] = true;
		});
		$(document).on( "click", "#" + _fieldPrefix + "_clearRelatedObject", function ( e ) {
			$( "#" +_fieldPrefix + "_valueContent" ).html( "" );
			$( "#" +_fieldPrefix ).val( null );
		} );
		// paging
		/*
		$(document).on('click', '.'+ _fieldPrefix + '_firstPage', function ( e ) {
			
		} );
		$(document).on('click', '.'+ _fieldPrefix + '_prevPage', function ( e ) {
			
		} );
		$(document).on('click', '.'+ _fieldPrefix + '_nextPage', function ( e ) {
			
		} );
		$(document).on('click', '.'+ _fieldPrefix + '_lastPage', function ( e ) {
			
		} );
		$(document).on('click', '.'+ _fieldPrefix + '_refresh', function ( e ) {
			
		} );
		*/
		// select click
		$(document).on( "click", "." + _fieldPrefix + "_dataRow", function ( e ) {
			var	dataid	=	$( e.currentTarget ).data( "dataid" ),
				name	=	$( e.currentTarget ).data( "name" ),
				subtype	=	$( e.currentTarget ).data( "subtype" ),
				categoryid	=	$( e.currentTarget ).data( "categoryid" ),
				attributeid	=	$( e.currentTarget ).data( "attributeid" ),
				sourcenodeid = $( e.currentTarget ).data( "sourcenodeid" );
			if( dataid  ) {
				// We make a query to get the displayed value
				return getDisplayedValue( name, sourcenodeid, dataid, categoryid, attributeid )
				.then( function( res ){
					name = res;
					var act = ( subtype == 144 )?"overview":"browse";
					var link = _settingsData.urlPrefix + "?func=ll&objaction=" + act + "&objid=" + dataid.toString() + "&nextUrl=" + _settingsData.nextUrl;
					link = "<a href='" + link + "'>" + name + "</a>";
					$( "#" +_fieldPrefix + "_valueContent" ).html( link );
					$( "#" +_fieldPrefix ).val( dataid );
					closeEditWindow();
				} )
				.caught( function( err ) {
					if( console ) {
						console.log( "Error.", err.message );
					}
				} )
			}
		} );
		
		$(document).on( "click", "." + _fieldPrefix + "_row", function ( e ) {
			var cat		=	$( e.currentTarget ).data( "category" ), 
				attr	=	$( e.currentTarget ).data( "attribute" ),
				id		=	$( e.currentTarget ).data( "id" ),
				name	=	$( e.currentTarget ).data( "name" );			
			$( "#" +_fieldPrefix + "_searchAttr_" + cat.toString() + "_" + attr.toString() ).val( id );
			$( "#" +_fieldPrefix + "_searchAttrView_" + cat.toString() + "_" + attr.toString() ).val( name );
			$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).css( { "display" : "none" } );
			$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).html( "" );
			selected[ cat.toString() + "_" + attr.toString()] = undefined;
		} );
		
		$(document).on( "click", "." + _fieldPrefix + "_clearDictAttr", function ( e ) {
			var cat		=	$( e.currentTarget ).data( "category" ), 
				attr	=	$( e.currentTarget ).data( "attribute" ),
				id		=	$( e.currentTarget ).data( "id" ),
				name	=	$( e.currentTarget ).data( "name" );			
			$( "#" +_fieldPrefix + "_searchAttr_" + cat.toString() + "_" + attr.toString() ).val( null );
			$( "#" +_fieldPrefix + "_searchAttrView_" + cat.toString() + "_" + attr.toString() ).val( null );
			$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).css( { "display" : "none" } );
			$( "#" +_fieldPrefix + "_searchAttrPopUp_" + cat.toString() + "_" + attr.toString() ).html( "" );
			selected[ cat.toString() + "_" + attr.toString()] = undefined;
		} );
		
		$( "#" + _fieldPrefix + "_popup_block_content").draggable( { handle:".popup_block_header_text" } );
		$( "#" + _fieldPrefix + "_popup_block_content" ).resizable( {minHeight: 250,minWidth: 200} );
		
		$( "#" + _fieldPrefix + "_popup_block_content" ).on( "resize", function( e, el ) {
			var h = $( "#" + _fieldPrefix + "_selectSearchFieldDiv" ).height(),
				w = $( "#" + _fieldPrefix + "_popup_block_page_content" ).width(),
				h1 = $( "#" + _fieldPrefix + "_popup_block_page_content" ).height();
				h2 =  $( "#" + _fieldPrefix + "_searchFieldContent" ).height();
			//$( "#" + _fieldPrefix + "_inner_searchRelatedObjects" ).css( { "height":"" + ( h2 ).toString() + "px" } );
			$( "#" + _fieldPrefix +"_popup_block_page_content").height( el.size.height - 100 );
			$( "#" + _fieldPrefix + "_resultDataContent" ).css( { "height":"" + ( h1 - h - 70 ).toString() + "px", "width":"" + ( w - 6 ).toString() + "px" } );
			$( "." +_fieldPrefix + "_searchAttrPopUp" ).css( { "display" : "none" } );
		} );
	};

	// prototype
	DocLinkAttr.prototype = {
		constructor: DocLinkAttr
	};
	// return module
	return DocLinkAttr;
})();