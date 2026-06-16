var displayAttrsCtrl = function ($scope, $http, $q, $window) {
	angular.element(document).ready( function () {
		$scope.categoriesList = commonData.categoriesList;
		$scope.displayedsettings = [{
			category: null,
			attribute:null,
			ordering:10000,
			delimiter:' | '
		}];
		
		$scope.addDisplayedAttrsRow = function(){
			if( $scope.displayedsettings.length <= 5 ) {
				$scope.displayedsettings.push({
					category: null,
					attribute:null,
					ordering:10000,
					delimiter:' | '
				});
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.delDisplayedAttrsRow = function( key ){
			var row = _.find( $scope.displayedsettings, { "$$hashKey":key } );
			if( row ) {
				if( $scope.displayedsettings.length > 1 ){
					var attributeRow = _.remove( $scope.displayedsettings, { "$$hashKey": key } );
				} else {
					$scope.searchsettings = [{
						category: null,
						attribute:null,
						type:null,
						DictionaryID:null,
						isDictionaty: false,
						showinsearch:false,
						requiredfield:false,
						name:''
					}];
				}
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.getAttrsOfCategory = function( catId ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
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
		
		$scope.categoryChange = function( key ) {
			var row = _.find( $scope.displayedsettings, { "$$hashKey":key } );
			if( row ) {
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
				return $scope.getAttrsOfCategory( row.category )
				.then( function( res ) {
					res =_.sortByAll(res, ['DisplayName']);
					_.forEach( res, function( el ) {
						el['DisplayName'] = el['DisplayName'];
					} );
					row.attributeList = res;
					row.attribute = null;
					row.type = null;
					row["DictionaryID"] = null;
					row["type"] = null;
					row["showinsearch"] = true;
					row["requiredfield"] = false;
					row.name = '';
				} )
				.caught( function( err ) {
					alert( err.message );
				} )
				.finally( function(){
					setTimeout( function() {
						$scope.saveSettings();
						$scope.$apply(); 
					}, 200 );
					$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
				} );
			}
		};
		
		$scope.orderingChange = function( key ) {
			var row = _.find( $scope.displayedsettings, { "$$hashKey":key } );
			if( row ) {
				if( !row.ordering ){
					row.ordering = 0;
				}
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.delimiterChange = function( key ) {
			var row = _.find( $scope.displayedsettings, { "$$hashKey":key } );
			if( row ) {
				if( !row.delimiter ){
					row.delimiter = '';
				}
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.attributeChange = function( key ) {
			var row = _.find( $scope.displayedsettings, { "$$hashKey":key } );
			if( row ) {
				return $scope.getAttrsOfCategory( row.category )
				.then( function( data ) {
					_.forEach( data, function( item ) {
						if( item.ID == row.attribute ){
							row.name = item.DisplayName;
							row.type = item.Type;
							switch( item.Type ) {
								case 600:
									row["DictionaryID"] = item["DictionaryID"];
								break;
								case 616:
									var attr = _.find( row.attributeList, { "ID": item.ID } );
									if( attr ){
										row["valueslist"] = [];
										_.forEach( attr.ValidValues, function( a ) {
											row["valueslist"].push( { "value":a, "name":a } );
										} );
									} else {
										row["valueslist"] = [];
									}
									row["DictionaryID"] = null;
								break;
								default:
									row["DictionaryID"] = null;
								break;
							}
						}
					} )
				} )
				.finally( function(){
					$scope.saveSettings();
					setTimeout(function(){ $scope.$apply(); });
				} );
			}
		};
		
		$scope.saveSettings = function() {
			var savedData = [];
			if( $scope.displayedsettings ){
				var newData = $.extend(true, [], $scope.displayedsettings );
				_.forEach( newData, function( data ) {
					if( data ){					
						
						if( data["attribute"] && data["category"] ){
							if( data['$$hashKey'] ) {
								delete data['$$hashKey'];
							}
							if( data['attributeList'] ) {
								delete data['attributeList'];
							}
							if( data['valueslist'] ) {
								delete data['valueslist'];
							}
							savedData.push( data );
						}
					} 
				} );			
			}
			$("#attrsForDisplayed").val( JSON.stringify( savedData ) );
		};		
		if( commonData.initAttrsForDisplayedSettings ) {
			$( '#fade_load' ).css( {'filter' : 'alpha(opacity=80)'} ).fadeIn( 1 );
			Promise.map( commonData.initAttrsForDisplayedSettings, function( item ) {
				return $scope.getAttrsOfCategory( item.category )
				.then( function( res ) {
					_.forEach( res, function( el ) {
						el['DisplayName'] = el['DisplayName'];
					} );
					return Promise.map( res, function( data ) {
						if( item["attribute"] == data.ID ) {
							item["name"] = data.DisplayName;
							item["type"] = data.Type;
							item["DictionaryID"] = ( data["DictionaryID"] ) ? data["DictionaryID"] : null;
							item["showinsearch"] = ( item["showinsearch"] ) ? true : false;
							item["requiredfield"] = ( item["requiredfield"] ) ? true : false;
							item["attributeList"] = res;
							return item;
						} else {
							if( !item["name"] ) {
								item["name"] = "";
								item["type"] = null;
								item["DictionaryID"] = null;
								item["showinsearch"] = false;
								item["requiredfield"] = false;
								return item;
							} else {
								return null;
							}
						}
					} )
				} )
			} )
			.then( function( res ) {
				var arr = [];
				_.forEach( res, function( elem ){
					var arrEl = _.compact( elem )[0];
					if( arrEl ) {
						arr.push( _.compact( elem )[0] );
					}
				} )
				$scope.displayedsettings = arr;
			} )
			.caught( function( err ) {
				
			} )
			.finally( function() {
				setTimeout(function(){ $scope.$apply(); });
				$scope.saveSettings();
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			} );
		};
	});
};

var searchAttrsCtrl = function ($scope, $http, $q, $window) {
	angular.element(document).ready( function () {
		$scope.categoriesList = commonData.categoriesList;
		$scope.deletedDefAttrCategoryAttributeList = [];
		$scope.eventInterval = null;
		$scope.wPopUpWindow = null;
		$scope.searchsettings = [{
			category: null,
			attribute:null,
			defaults:[],
			type:null,
			DictionaryID:null,
			isDictionaty:false,
			showinsearch:false,
			orAnd:"and",
			requiredfield:false,
			name:''			
		}];
		$scope.getDictionaryValues = function( dictId, query ){
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: commonData.urlPrefix,
				data: {
					"func"					:	"kpodictionaries.getLiveSearchDataForAttribute",
					"currentDictionaryID"	: dictId,
					"dictionaryTableName"	: "",
					"query": query
				}
			} ) )
			.then( function( res ){
				if( res.ok && res.data.length > 0 ) {
					return res.data
				} else {
					return null
				}
			} )
		};
		
		$scope.dictionaryValueSelectCallback = function ( key, defKey ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				var def = _.find( row['defaults'], { "$$hashKey":defKey } );
				if( def ) {
					$scope.saveSettings();
					setTimeout(function(){ $scope.$apply(); });
				}
			}
		};
		$scope.livesearchInitValue = function ( key, defKey ) {
			 var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
				if( row ) {
					var def = _.find( row['defaults'], { "$$hashKey":defKey } );
					if( def ) {
						setTimeout(function(){ $scope.$apply(); });
					}
				}
		};
		$scope.mySearchCallback = function ( key, defKey ) {
		   var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				var def = _.find( row['defaults'], { "$$hashKey":defKey } );
				if( def ) {
					return $scope.getDictionaryValues( row.DictionaryID, def.query )
					.then( function( data ){
						/*
						 var defer = $q.defer();
						  defer.resolve([
							{ city: "nailuva", state: "ce", country: "fiji", aaa: "aaa"},
							{ city: "suva", state: "ce", country: "fiji", aaa: "aaa"}
						  ]);
						 
						  return defer.promise
						*/
						return data;
					} )
					.finally( function() {
						setTimeout(function(){ $scope.$apply(); });
					} )
				}
			}
		};
		if( commonData.initAttrsSettings ) {
			$( '#fade_load' ).css( {'filter' : 'alpha(opacity=80)'} ).fadeIn( 1 );
			Promise.map( commonData.initAttrsSettings, function( item ) {
				return $scope.getAttrsOfCategory( item.category )
				.then( function( res ) {
					_.forEach( res, function( el ) {
						el['DisplayName'] = /*"( " + el['Type'].toString() + " ) " + */el['DisplayName'];
					} );
					return Promise.map( res, function( data ) {
						if( item["attribute"] == data.ID ){
							item["name"] = data.DisplayName;
							item["type"] = data.Type;
							item["defaults"] = ( item[ "defaults" ] ) ? item[ "defaults" ] : [];
							item["DictionaryID"] = ( data["DictionaryID"] ) ? data["DictionaryID"] : null;
							item["isDictionaty"] = ( data["DictionaryID"] ) ? true : false;
							item["showinsearch"] = ( item["showinsearch"] ) ? true : false;
							item["orAnd"] = ( item["orAnd"] ) ? item["orAnd"] : "and";
							item["requiredfield"] = ( item["requiredfield"] ) ? true : false;
							item["attributeList"] = res;
							switch ( item["type"] ) {
								case 600:
									item["valueslist"] = [];
									_.forEach( item.defaults, function( e ) {
										item["valueslist"].push( { "value":{ "value" : e.value, "name" : e.name } } );
									} );
									item.defaults = item["valueslist"];
									return item;
								break;
								case 616:
									item["valueslist"] = [];
									_.forEach( data.ValidValues, function( a ) {
										item["valueslist"].push( { "value" : a, "name" : a } );
									} );
									return item;
								break;
								case 10:
									item["valueslist"] = [];
									_.forEach( data.ValidValues, function( a ) {
										item["valueslist"].push( { "value" : a, "name" : a } );
									} );
									return item;
								break;
								case 14:
									return Promise.map( item.defaults, function( dv ) {
										return $scope.getUserByID( dv.value )
										.then( function( user ) {
											if( user ) {
												dv["viewvalue"] = user.Name + " " + (user.FirstName)?user.FirstName:'' + " " + (user.LastName)?user.LastName:'';
												return dv;
											} else {
												return null;
											}
										} )
									} )
									.then( function( users ) {
										return item;
									} )
									.finally( function() {
										
									} )
								break;
								case 615:
									return Promise.map( item.defaults, function( dv ) {
										return $scope.getUserByID( dv.value )
										.then( function( user ) {
											if( user ) {
												var fm = (user.FirstName)?user.FirstName:"";
												var lm = (user.LastName)?user.LastName:"";
												var un = (user.Name)?user.Name:"";
												dv["viewvalue"] = un + " " + fm + " " + lm;
												return dv;
											} else {
												return null;
											}
										} )
									} )
									.then( function( users ) {
										return item;
									} )
									.finally( function() {
										
									} )
								break;
								default:
									return item;
								break;
							}
						} else {
							if( !item["name"] ) {
								item["name"] = "";
								item["type"] = null;
								item["defaults"] = [];
								item["DictionaryID"] = null;
								item["isDictionaty"] = false;
								item["showinsearch"] = false;
								item["requiredfield"] = false;
								return item;
							} else {
								return null;
							}
						}
					} )
				} )
			} )
			.then( function( res ) {
				var arr = [];
				_.forEach( res, function( elem ){
					var arrEl = _.compact( elem )[0];
					if( arrEl ) {
						arr.push( _.compact( elem )[0] );
					}
				} )
				$scope.searchsettings = arr;
			} )
			.caught( function( err ) {
				
			} )
			.finally( function(){
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			} );
		};
		
		$scope.getUserByID = function( uID ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"	:	"pawdattributes.getUserByID",
					'userID'	:	uID
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					var user = res.data;
					return user;
				} else {
					throw new Error( res.errMsg );
				}
			} )
		};
		
		$scope.selectUser = function( key, defKey ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				var def = _.find( row['defaults'], { "$$hashKey":defKey } );
				if( def ) {
					var windowWidth = 600,
						windowHeight = 440,
						dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
						dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
						screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
						screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
						leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
						toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
					$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&title=" + commonData.selectUserXLATEMsg + 
							"&DisplayUserName&NoGroups=FALSE&NoGroupsSelectable=TRUE" + 
							"&formname=EditAttrForm" + 
							"&fieldprefix=changedUserField", 
							'', 
							'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
					if ( !$scope.eventInterval ) {
						$scope.eventInterval = window.setInterval( function() {
							try {
								if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
									window.clearInterval( $scope.eventInterval );
									//
									def["value"] = document.EditAttrForm.changedUserField_ID.value;
									def["viewvalue"] = document.EditAttrForm.changedUserField_Name.value;
									document.EditAttrForm.changedUserField_ID.value = null;
									document.EditAttrForm.changedUserField_Name.value = null;
									$scope.saveSettings();
									setTimeout(function(){ $scope.$apply(); });
									//
									$scope.eventInterval = null;
									$scope.wPopUpWindow = null;
								}
							} catch( e ){
								if( console ) {
									console.log( "Error: ", e );
								}
								$scope.eventInterval = null;
								$scope.wPopUpWindow = null;
							}
						}, 300 );
					}
				}
			}
		};
		
		$scope.changeOrAnd = function( key ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.changeShowinsearch = function( key ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				if( row.showinsearch ) {
					row.requiredfield = false
				} 
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.changeRequired = function( key ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				if( row.requiredfield ) {
					row.showinsearch = false
				}
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
			
		};
		
		$scope.clickDateField = function( key, defKey ) {	
			//if( !$( "#date_" + key + "_" + defKey ).datepicker() ) {
			if( $( "#date_" + key + "_" + defKey ).data("datepicker") == null){
				$( "#date_" + key + "_" + defKey ).datepicker( {
					numberOfMonths: 1,
					showButtonPanel: true,
					showAnim: "show",
					dateFormat: 'dd/mm/yy',
					changeMonth:true,
					changeYear:true,
					//buttonImage: _settingsData.imgPrefix + "datepicker.gif",
					buttonImageOnly: true,
					autoSize: true,
					monthNamesShort:commonData.monthNamesShort,
					monthNames:		commonData.monthNames,
					dayNamesMin:	commonData.dayNamesMin,
					dayNamesShort:	commonData.dayNamesShort,
					dayNames:	commonData.dayNames,
					prevText:	commonData.prevText,
					nextText:	commonData.nextText,
					onSelect:function() {					
						var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
						if( row ) {
							var def = _.find( row['defaults'], { "$$hashKey":defKey } );
							if( def ) {
								def["value"] = $( "#date_" + key + "_" + defKey ).val();
								$scope.saveSettings();
								setTimeout(function(){ $scope.$apply(); });
							}
						}
					}
				});
			}
			setTimeout(function(){ 
				$scope.$apply();
				$( "#date_" + key + "_" + defKey ).datepicker('show');
			}, 100 );
			
		}
		$scope.getAttrsOfCategory = function( catId ) {
			return Promise.resolve( $.ajax({
				type: "POST",				
				url: urlPrefix,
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
		/*
		$scope.changeDictionaryValue = function( setKey, defKey ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":setKey } );
			if( row ) {
				var def = _.find( row, { "$$hashKey":defKey } );
				if( def ) {
					switch( event.keyCode ){
					case 40: //down
						
					break;
					case 38: //up
						
					break;
					case 13: //enter
						
					break;
				}
			}
		};
		*/
		$scope.attributeChange = function( key ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				return $scope.getAttrsOfCategory( row.category )
				.then( function( data ) {
					_.forEach( data, function( item ) {
						if( item.ID == row.attribute ){
							row.name = item.DisplayName;
							row.type = item.Type;
							switch( item.Type ) {
								case 600:
									row["DictionaryID"] = item["DictionaryID"];
									row["isDictionaty"] = item["isDictionaty"];
								break;
								case 616:
									var attr = _.find( row.attributeList, { "ID": item.ID } );
									if( attr ){
										row["valueslist"] = [];
										_.forEach( attr.ValidValues, function( a ) {
											row["valueslist"].push( { "value":a, "name":a } );
										} );
									} else {
										row["valueslist"] = [];
									}
									row["DictionaryID"] = null;
									row["isDictionaty"] = false;
								break;
								default:
									row["DictionaryID"] = null;
									row["isDictionaty"] = false;
								break;
							}
						}
					} )
				} )
				.finally( function(){
					$scope.saveSettings();
					setTimeout(function(){ $scope.$apply(); });
				} );
			}
		};
		
		$scope.categoryChange = function( key ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
				return $scope.getAttrsOfCategory( row.category )
				.then( function( res ) {
					res =_.sortByAll(res, ['DisplayName']);
					_.forEach( res, function( el ) {
						el['DisplayName'] = /*"( " + el['Type'].toString() + " ) " + */el['DisplayName'];
					} );
					row.attributeList = res;
					row.attribute = null;
					row.type = null;
					row["defaults"] = [];
					row["DictionaryID"] = null;
					row["type"] = null;
					row["isDictionaty"] = false;
					row["showinsearch"] = true;
					row["requiredfield"] = false;
					row.name = '';
				} )
				.caught( function( err ) {
					alert( err.message );
				} )
				.finally( function(){
					setTimeout( function() {
						$scope.saveSettings();
						$scope.$apply(); 
					}, 200 );
					$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
				} );
			}
		};
		
		$scope.addsearchsettingsRow = function(){
			if( $scope.searchsettings.length <= 5 ) {
				$scope.searchsettings.push({
					category: null,
					attribute:null,
					type:null,
					defaults:[],
					DictionaryID:null,
					isDictionaty: false,
					showinsearch:false,
					requiredfield:false,
					name:''
				});
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.addDefaultValueRow = function( setKey ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":setKey } );
			if( row ) {
				row["defaults"].push({
					
				});
			}
		};
		
		$scope.delDefValuesRow = function( key, defKey ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				var def = _.find( row['defaults'], { "$$hashKey":defKey } );
				if( def ) {
					_.remove( row['defaults'], { "$$hashKey": defKey } );	
					$scope.saveSettings();
					setTimeout(function(){ $scope.$apply(); });
				}
			}
		};
		
		$scope.delsearchsettingsRow = function( key ){
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				if( $scope.searchsettings.length > 1 ){
					var attributeRow = _.remove( $scope.searchsettings, { "$$hashKey": key } );
				} else {
					$scope.searchsettings = [{
						category: null,
						attribute:null,
						type:null,
						defaults:[],
						DictionaryID:null,
						isDictionaty: false,
						showinsearch:false,
						requiredfield:false,
						name:''
					}];
				}
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.attributeDefChange = function( key, defKey ) {
			var row = _.find( $scope.searchsettings, { "$$hashKey":key } );
			if( row ) {
				var def = _.find( row['defaults'], { "$$hashKey":defKey } );
				if( def ) {
					$scope.saveSettings();
					setTimeout(function(){ $scope.$apply(); });
				}
			}
		};
		
		$scope.saveSettings = function() {
			var savedData = [];
			if( $scope.searchsettings ){
				var newData = $.extend(true, [], $scope.searchsettings );
				_.forEach( newData, function( data ) {
					if( data ){
						if( data["attribute"] && data["category"] ){
							if( data['$$hashKey'] ) {
								delete data['$$hashKey'];
							}
							if( data['attributeList'] ) {
								delete data['attributeList'];
							}
							if( data['valueslist'] ) {
								delete data['valueslist'];
							}
							
							_.forEach( data['defaults'], function( def ) {
								if( def['$$hashKey'] ) {
									delete def['$$hashKey'];
								}
								if( def['viewvalue'] ) {
									delete def['viewvalue'];
								}
								if( !def['value'] ) {
									delete def;
								}
								if( def['query'] || def['query'] == "" ) {
									delete def['query'];
								}
								if( def['value'] && def['value']['$$hashKey'] && !def['value']['id'] ) {
									delete def['value'];
								}
								if( def['value'] && def['value'] ) {
									if( def['value']['id'] ) {
										def['name'] = def['value']['name'];
										def['value'] = def['value']['id'];
									}
									if( def['value']['value'] ) {
										def['name'] = def['value']['name'];
										def['value'] = def['value']['value'];
									}
								}
							} );
							
							savedData.push( data );
						}
					} 
				} );
			}
			$("#attrsForSearch").val( JSON.stringify( savedData ) );
		}
	});
};