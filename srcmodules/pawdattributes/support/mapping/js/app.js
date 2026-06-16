var app = angular.module( 'MapApp', ['MavAngularDirectives'] );
app.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {
				 return {
					 'width': '100%',
					 'height': ( newValue.h - 290 ),
				 };
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	};
});

app.controller('mapCtrl', function($scope, $timeout ) {
	
	$scope.existsClassifications = existsClassifications;
	$scope.existsCategories = existsCategories;
	$scope.settingsData = [];
	$scope.permissionsClassifications = [];
	$scope.deniedClassifications = [];
	$scope.pageCount = pageCount;
	$scope.countRecords = countRecords;
	$scope.recordsOnPage = 4;
	$scope.currentPage = 1;
	$scope.isConfirm = true;
	$scope.confirmTitle = "";
	$scope.confirmMessage = "";
	$scope.permitedClassificationsChange = false;
	$scope.deniedClassificationsChange = false;
	$scope.modalScope = null;
	
	$scope.addPermissionsRow = function() {
		$scope.permissionsClassifications.push({
			classification: null
		});
		$scope.permitedClassificationsChange = true;
	};
	
	$scope.addDeniedRow = function() {
		$scope.deniedClassifications.push({
			classification: null
		});
		$scope.deniedClassificationsChange = true;
	};
	
	$scope.delPermissionsRow = function( key ) {
		var row = _.find( $scope.permissionsClassifications, { "$$hashKey": key } )
		if( row ) {
			$scope.modalScope.confirm( translates.message, translates.areYouSureDeleteRecord, "quest")
			.then( function( res ) {
				if( res ){
					var settingItem = _.remove( $scope.permissionsClassifications, { "$$hashKey": key } );
					$scope.permitedClassificationsChange = true;
				}
			} )
			.finally( function(){
				setTimeout( function(){ $scope.$apply(); } );
			})
		}
	};
	
	$scope.delDeniedRow = function( key ) {
		var row = _.find( $scope.deniedClassifications, { "$$hashKey": key } )
		if( row ) {
			$scope.modalScope.confirm( translates.message, translates.areYouSureDeleteRecord, "quest")
			.then( function( res ) {
				if( res ){
					var settingItem = _.remove( $scope.deniedClassifications, { "$$hashKey": key } );
					$scope.deniedClassificationsChange = true;
				}
			} )
			.finally( function(){
				setTimeout( function(){ $scope.$apply(); } );
			})
		}
	};
	
	$scope.savePermitedClassifications = function() {
		var savedData = [];
		var newObj = $.extend(true, {}, $scope.permissionsClassifications );
		_.forEach( newObj, function( obj ) {
			if( obj['classification'] ) {
				savedData.push( obj['classification'] );
			}
		} );
		$scope.modalScope.confirm( translates.message, translates.areYouSureDeleteRecord, "quest")
		.then( function( res ) {
			if( res ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: urlPrefix,
					data: {
						"func"	:	"pawdatrributesadmin.saveMapPermitedClassifications",
						"classifications" : "{" + _.map(savedData).join(', ') + "}"
					}
				} ) )
				.then( function( data ) {
					if( data.ok ) {
						$scope.modalScope.alert(translates.message, translates.successfullySaved, "message");
						$scope.permitedClassificationsChange = false;
					} else {
						throw new Error( data.errMsg );
					}
				} )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( translates.error, err.message, "error");
		} )
	};
	$scope.changeDeniedClassification = function() {
		$scope.deniedClassificationsChange = true;
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	$scope.changePermitedClassification = function() {
		$scope.permitedClassificationsChange = true;
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	$scope.saveDeniedClassifications = function() {
		var savedData = [];
		var newObj = $.extend(true, {}, $scope.deniedClassifications );
		_.forEach( newObj, function( obj ) {
			if( obj['classification'] ) {
				savedData.push( obj['classification'] );
			}
		} );
		$scope.modalScope.confirm( translates.message, translates.areYouSure, "quest")
		.then( function( res ) {
			if( res ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: urlPrefix,
					data: {
						"func"	:	"pawdatrributesadmin.saveMapDeniedClassifications",
						"classifications" : "{" + _.map(savedData).join(', ') + "}"
					}
				} ) )
				.then( function( data ) {
					if( data.ok ) {
						$scope.modalScope.alert( translates.message, translates.successfullySaved, "message" );
						$scope.deniedClassificationsChange = false;
					} else {
						throw new Error( data.errMsg );
					}
				} )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert(  translates.error, err.message, "error");
		} )
	};
	$scope.nextPage = function() {
		if( $scope.currentPage < $scope.pageCount ){
			$scope.currentPage = $scope.currentPage + 1;
			$scope.init();
		}
	};
	
	$scope.prevPage = function() {
		if( $scope.currentPage > 1 ){
			$scope.currentPage = $scope.currentPage - 1;
			$scope.init();
		}
	};
	
	$scope.firstPage = function() {
		if( $scope.currentPage != 1 ){
			$scope.currentPage = 1;
			$scope.init();
		}
	};
	
	$scope.lastPage = function() {
		if( $scope.currentPage != $scope.pageCount ){
			$scope.currentPage = $scope.pageCount;
			$scope.init();
		}
	};
	
	$scope.refresh = function() {
		$scope.init();		
		var round = Math.round( ( $scope.countRecords - 1 ) / $scope.recordsOnPage );
		if ( round * $scope.recordsOnPage < ( $scope.countRecords ) ){
			round++;
		}
		$scope.pageCount = round;
		setTimeout( function(){ $scope.$apply(); } );
	};
	
	$scope.changeAttributeObj = function( settingsKey, attrsKey, old ) {
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } );
		if( settingItem ) {
			var attributeRow = _.find( settingItem.attrs, { "$$hashKey": attrsKey } )
			if( attributeRow ) {
				var objAttrId = attributeRow.objAttrId;
				var objCategoryId = attributeRow.objCategoryId;
				return Promise.resolve( $.ajax({
					type: "POST",
					url: urlPrefix,
					data: {
						"func"	:	"pawdatrributesadmin.checkMapAttrsType",
						"objAttrId" : ( attributeRow.objAttrId )?attributeRow.objAttrId:-1,
						"objCategoryId" : ( attributeRow.objCategoryId )?attributeRow.objCategoryId:-1,
						"attrId" : ( attributeRow.attrId )?attributeRow.attrId:-1,
						"categoryId" : ( attributeRow.categoryId )?attributeRow.categoryId:-1
					}
				}) )
				.then( function( res ){
					if( res.ok ) {
						var exist = _.find( settingItem.attrs, function(o) { return ( o.objAttrId == objAttrId && o.objCategoryId == objCategoryId && o.$$hashKey != attrsKey ); } )
						if( exist ){
							attributeRow.objAttrId = (old || old == 0 )?old:null;
							attributeRow.objOldValue = (old || old == 0 )?old:null;
							setTimeout( function(){ 
								$scope.modalScope.alert( translates.message, translates.attributeIsExist, "message");
							}, 200 );
						} else {
							settingItem.changed = true;
						}
					} else {
						attributeRow.objAttrId = (old || old == 0 )?old:null;
						attributeRow.objOldValue = (old || old == 0 )?old:null;
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){ 
						$scope.modalScope.alert(  translates.error, err.message, "error");
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){ 
						$scope.$apply();
					}, 200 );
				} )
			}
		}
	};
	
	$scope.changeAttribute = function( settingsKey, attrsKey, old ) {
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } );
		if( settingItem ) {
			var attributeRow = _.find( settingItem.attrs, { "$$hashKey": attrsKey } )
			if( attributeRow ) {
				return Promise.resolve( $.ajax({
					type: "POST",
					url: urlPrefix,
					data: {
						"func"	:	"pawdatrributesadmin.checkMapAttrsType",
						"objAttrId" : ( attributeRow.objAttrId )?attributeRow.objAttrId:-1,
						"objCategoryId" : ( attributeRow.objCategoryId )?attributeRow.objCategoryId:-1,
						"attrId" : ( attributeRow.attrId )?attributeRow.attrId:-1,
						"categoryId" : ( attributeRow.categoryId )?attributeRow.categoryId:-1
					}
				}) )
				.then( function( res ){
					if( res.ok ) {
						settingItem.changed = true;
					} else {
						attributeRow.attrId = (old || old == 0 )?old:null;
						attributeRow.oldValue = (old || old == 0 )?old:null;
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					setTimeout( function(){ 
						$scope.modalScope.alert( translates.error, err.message, "error")
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){ 
						$scope.$apply();
					}, 200 );
				} )
			}
		}
	};
	
	$scope.changeClassification = function( settingsKey, old ) {
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } );
		var isError = false;
		if( settingItem ) {
			settingItem.oldValue = settingItem.classification;
			$scope.modalScope.loading( "Waiting...");
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: urlPrefix,
				data: {
					"func"	:	"pawdatrributesadmin.checkExistSavedClassification",
					"ClassID"	:	settingItem.classification
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					if( res.data[0].countClass > 0 ) {
						settingItem.classification = (old || old == 0 )?old:null;
						settingItem.oldValue = (old || old == 0 )?old:null;
						setTimeout( function(){ 
							$scope.modalScope.alert( translates.warning, translates.classificationIsExist, "message");
						}, 200 );
					} else {
						settingItem.changed = true;
					}
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				isError = true;
				setTimeout( function(){ 
					$scope.modalScope.alert( translates.error, err.message, "error");
				}, 200 );
			} )
			.finally( function() {
				if( !isError ){
					$scope.modalScope.close();
				}
				isError = false;
				setTimeout( function(){ $scope.$apply(); } );
			})
		}
	};
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"sscommon.GetAttrsOfCategory",
				"CatID"	:	catId
			}
		}) )
		.then( function( res ){
			if( res.OK ) {
				return _.sortByAll( res.value, ['DisplayName']);
			} else {
				throw new Error( res.ErrMsg );
			}
		} )
	};
	
	$scope.changeCategory = function( settingsKey, attrsKey  ) {
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } )
		if( settingItem ) {
			settingItem.changed = true;
			var attributeRow = _.find( settingItem.attrs, { "$$hashKey": attrsKey } )
			if( attributeRow ) {
				return $scope.getAttrsOfCategory( attributeRow.categoryId )
				.then( function( res ){
					attributeRow.attributes = res;
					attributeRow.AttrId = null;
				} )
				.finally( function() {
					setTimeout( function(){ $scope.$apply(); } );
				})
			}
		}
	};
	
	$scope.objChangeCategory = function( settingsKey, attrsKey  ) {
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } )
		if( settingItem ) {
			settingItem.changed = true;
			var attributeRow = _.find( settingItem.attrs, { "$$hashKey": attrsKey } )
			if( attributeRow ) {
				return $scope.getAttrsOfCategory( attributeRow.objCategoryId )
				.then( function( res ){
					attributeRow.objattributes = res;
					attributeRow.objAttrId = null;
				} )
				.finally( function() {
					setTimeout( function(){ $scope.$apply(); } );
				})
			}
		}
	};
	
	$scope.saveRowSettings = function( settingsKey ) {
		var isError = false;
		var newObj = $.extend(true, {}, $scope.settingsData );
		var settingItem = _.find( newObj, { "$$hashKey": settingsKey } )
		if( settingItem ) {
			_.forEach( settingItem.attrs, function( attr ) {
				delete attr['attributes'];
				delete attr['objattributes'];
				if( attr['$$hashKey'] ) {
					delete attr['$$hashKey'];
				}
				if( attr['oldValue'] || attr['oldValue'] === null) {
					delete attr['oldValue'];
				}
			} );
			if( settingItem['oldValue'] ) {
				delete settingItem['oldValue'];
			}
			if( settingItem['changed'] ) {
				delete settingItem['changed'];
			}
			if( settingItem['$$hashKey'] ) {
				delete settingItem['$$hashKey'];
			}
			var strSavedData = JSON.stringify( settingItem );
			$scope.modalScope.loading( "Waiting...");
			Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"	:	"pawdatrributesadmin.saveDataAttrMapRow",
					"data"	:	strSavedData
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } )
					if( settingItem ) {
						settingItem.changed = false;
						$scope.countRecords++;
						if( $scope.currentPage === 0 ){
							$scope.currentPage = 1;
						}
						if( $scope.pageCount === 0 ) {
							 $scope.pageCount = 1;
						}
					}
					setTimeout( function(){ 
						//$scope.modalScope.alert( translates.warning, translates.successfullySaved, "message");
					}, 200 );
					
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {	
				isError = true			
				setTimeout( function(){ 
					$scope.modalScope.alert( translates.error, err.message, "error");
				}, 200 );
			} )
			.finally( function() {
				if( !isError ){
					$scope.modalScope.close();
				}
				isError = false;
				setTimeout( function(){ $scope.$apply(); } );
			})
		}
	};
	
	$scope.submitSettingsRow = function( key ) {
		setTimeout( function(){
			$("#buttonSubmitForm_" + key).click(); 
		} );
	};
	
	$scope.addSettingsRow = function() {
		var settingItem = { 
			attrs: [
			   { attributes:[],
				 attrId: null,
				 categoryId: null,
				 objAttrId: null,
				 objategoryId: null
			   }
			],
			changed:true,
			classification: null
		};
		$scope.settingsData.push( settingItem );
	};
	
	$scope.deleteSettingsRow = function( settingsKey ) {
		var isError = false;
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } );
		if( settingItem ) {
			$scope.modalScope.confirm( translates.message, translates.areYouSureDeleteRecord, "quest")
			.then( function( res ) {
				if( res ){
					$scope.modalScope.loading( "Waiting...");
					Promise.resolve( $.ajax({
						type: "POST",
						url: urlPrefix,
						data: {
							"func"	:	"pawdatrributesadmin.deleteDataAttrMapRow",
							"classId"	:	settingItem.classification
						}
					}) )
					.then( function( res ){
						if( res.ok ) {
							var settingItem = _.remove( $scope.settingsData, { "$$hashKey": settingsKey } );
							$scope.countRecords--;
							if( $scope.countRecords === 0 ){
								 $scope.pageCount = 0;
							}
						} else {
							throw new Error( res.errMsg );
						}
					} )
					.caught( function( err ) {
						isError = true;
						setTimeout( function(){
							$scope.modalScope.alert( translates.error, err.message, "error");
						}, 200 );
					} )
					.finally( function() {
						if( !isError ) {
							$scope.modalScope.close();
						}
						isError = false;
						setTimeout( function(){ $scope.$apply(); } );
					})
				}
			} )
			.finally( function(){
				setTimeout( function(){ $scope.$apply(); } );
			})
		}
	};
	
	$scope.addAttributeToRow = function( settingsKey ) {
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } )
		if( settingItem ) {
			settingItem.changed = true;
			settingItem.attrs.push({
				attributes:[],
				attrId: null,
				categoryId: null,
				objAttrId: null,
				objategoryId: null
			});
		};
	};
	
	$scope.deleteAttributeOfRow = function( settingsKey, attrsKey ){
		var settingItem = _.find( $scope.settingsData, { "$$hashKey": settingsKey } );
		if( settingItem ) {
			settingItem.changed = true;
			var attributeRow = _.remove( settingItem.attrs, { "$$hashKey": attrsKey } );
			setTimeout( function(){ $scope.$apply(); } );
		}
	};
	
	$scope.init = function(){
		$scope.isError = false;
		$scope.permissionsClassifications = [];
		$scope.deniedClassifications = [];
		_.forEach( mapPermitedClassifications, function( c ) {
			$scope.permissionsClassifications.push( {
				classification: c
			} )
		} );
		_.forEach( mapDeniedClassifications, function( c ) {
			$scope.deniedClassifications.push( {
				classification: c
			} )
		} );
		
		$scope.modalScope.loading( "Waiting...");
		Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.getDataAttrMapRow",
				"currentPage": $scope.currentPage
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				var rowItem = null, data = res.data;
				var	initialData = [];
				var currentClass = null;
				var i = 0;
				return Promise.map( data, function( d ) {
					return $scope.getAttrsOfCategory( d.CatID )
					.then( function( res ){	
						return $scope.getAttrsOfCategory( d.ObjCatID )
						.then( function( res1 ){	
							return {	"classId":d.ClassID,
										"attrId": d.AttrID,
										"categoryId": d.CatID,
										"objAttrId": d.ObjAttrID,
										"objCategoryId": d.ObjCatID,
										"attributes": res,
										"objattributes": res1
									}
							});
					})
				} )
				.then( function( results ){
					_.forEach( results, function( d ) {
						if( currentClass !== d.classId ) {
							currentClass = d.classId;
							if( rowItem ){
								initialData.push( rowItem );
							}
							i = 0;
							rowItem = {};
							rowItem.changed = false;
							rowItem.classification = d.classId;
							rowItem.attrs = [];
							rowItem.attrs.push( { "attrId": d.attrId, "categoryId": d.categoryId, "objAttrId": d.objAttrId, "objCategoryId": d.objCategoryId, "attributes": d.attributes, "objattributes": d.objattributes });
						} else {
							rowItem.attrs.push( { "attrId": d.attrId, "categoryId": d.categoryId, "objAttrId": d.objAttrId, "objCategoryId": d.objCategoryId, "attributes": d.attributes, "objattributes": d.objattributes });
						}
						i++;
					});
					if( rowItem ) {
						initialData.push( rowItem );
					}
					$scope.settingsData = initialData;
				} )
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.isError = true;
			setTimeout( function() { 
				$scope.modalScope.alert( translates.error, err.message, "error");
			}, 200 );
		} )
		.finally( function() {
			if( !$scope.isError ) {
				$scope.modalScope.close();
			}
			$scope.isError = false;
			setTimeout( function(){ $scope.$apply(); } );
		})
	};
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
});