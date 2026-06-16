var CallSAPRequestCtrl = function ( $scope, $http, $q ) {
	$scope.tr = testInitData.tr;
	$scope.testSAPSystemID = testInitData.testSAPSystemID;
	$scope.testRFCName = testInitData.testRFCName;
	$scope.testRFCOutputParam = testInitData.testRFCOutputParam;
	$scope.testRFCInputParam = testInitData.testRFCInputParam;
	$scope.testRFCInputParamValue = testInitData.testRFCInputParamValue;
	$scope.sapResultContent = "";
	$scope.sapRequest = function() {
		var contentElement = $( "#sapResultContent" );
		contentElement.text( "" );
		$('#fade_modal_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		$scope.rRata = {
			"func"			:	"pawdattributes.testSAPRFCFunc",
			"SAPSystemID"	:	$scope.testSAPSystemID,
			"RFCFuncName"	:	$scope.testRFCName,
			"RFCOutputParam"	: $scope.testRFCOutputParam,
			"RFCInputParam" : 	$scope.testRFCInputParam,
			"RFCInputParamValue" :	$scope.testRFCInputParamValue
		};
		Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: $scope.rRata
		}) )
		.then( function( res ){
			if( contentElement ) {
				contentElement.text( "Request data: " + JSON.stringify( $scope.rRata ) );
			}
			if( typeof(res) === 'object' ){
				$scope.sapResult = JSON.stringify( res );
			} else {
				$scope.sapResult = res
			}
			if( contentElement ) {
				contentElement.text( contentElement.text() + "\n\n Response data: \n\n" + $scope.sapResult );
			};
		} )
		.caught( function( err ) {
			$scope.sapResult = err.message
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); }, 200 );
			$('#fade_modal_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		} )
	};
};
var TestCallSAPCtrl = function ( $scope, $http, $q ) {
	angular.element( document ).ready( function () {
		$scope.callSAP = function( windowid ) {
			var marginTop		=	-1 * 615/2,
				marginLeft	=	-1 * 600/2;
			$("#" + windowid + "_content").css({'height':615, 'height':600, 'margin-top': marginTop, 'margin-left': marginLeft });
			angular.element( "#" + windowid ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
		};
	} )
};

var RFCOutputMapCtrl = function ($scope, $http, $q) {
	angular.element(document).ready( function () {
		$scope.ExistsMapData = initRFCInput.DataMapping;
		//$scope.ExistsMapData = [];
		$scope.addMapRow = function() {
			$scope.ExistsMapData.push({
				"selected": ( $scope.ExistsMapData.length == 0)?true:false,
				"ordering": true,
				"fieldName": "",
				"viewFieldName": ""
			})
		}
		
		$scope.changeSelected = function( key ) {
			
			var row = _.find( $scope.ExistsMapData, { "$$hashKey": key } );
			if( row ) {
				_.forEach( $scope.ExistsMapData, function( item ) {
					if( item['$$hashKey'] == key ) {
						item['selected'] = row['selected']
					}
				});
				$scope.update();
			}
			/*
			
			var row = _.find( $scope.ExistsMapData, { "$$hashKey": key } );
			if( row ) {
				_.forEach( $scope.ExistsMapData, function( item ) {
					if( item['$$hashKey'] != key && row['selected'] == true ){
						item['selected'] = !row['selected']
					}
				});
				if( row['selected'] == false ) {
					 row['selected'] = true;
				}
				$scope.update();
			}
			*/
		};
		
		$scope.changeOrdering = function( key ) {
			// Р’С‹Р±РѕСЂ РЅРµСЃРєРѕР»СЊРєРёС… Р·РЅР°С‡РµРЅРёР№
			var row = _.find( $scope.ExistsMapData, { "$$hashKey": key } );
			if( row ) {
				_.forEach( $scope.ExistsMapData, function( item ) {
					if( item['$$hashKey'] == key ) {
						item['ordering'] = row['ordering']
					}
				});
				$scope.update();
			}
		};
		
		$scope.changeField = function( key ) {
			var row = _.find( $scope.ExistsMapData, { "$$hashKey": key } );
			if( row ) {
				$scope.update();
			}
		};
		
		$scope.changeViewField = function( key ) {
			$scope.changeField( key );
		};
		
		$scope.deleteMapRow = function( key ) {
			var row = _.find( $scope.ExistsMapData, { "$$hashKey": key } );
			var settingItem = _.remove( $scope.ExistsMapData, { "$$hashKey": key } );
			$scope.update();
		};
		
		$scope.update = function() {
			var buf=[];
			_.forEach( $scope.ExistsMapData, function( item ) {
				buf.push( {
					"selected": item.selected,
					"ordering": item.ordering,
					"fieldName": item.fieldName,
					"viewFieldName": item.viewFieldName
				});
			});
			$("#DataMapping").val( JSON.stringify( buf ) );
			setTimeout( function(){ $scope.$apply(); } );
		};
		
		$scope.init = function(){
			$scope.update();
		};
		
		$scope.init();
	});
};

var RFCInputAttributeValueCtrl = function ($scope, $http, $q) {
	angular.element(document).ready(function () {
		$scope.location = initRFCInput.location;
		$scope.ExistsCatData = initRFCInput.ExistsCatData;
		$scope.RFCInputCategoryValue = initRFCInput.RFCInputCategoryValue;
		$scope.RFCInputAttributeValue = initRFCInput.RFCInputAttributeValue;
		$scope.RFCInputAttributes = [];
		
		$scope.changeLocation = function( loc ) {
			if( loc ) {
				$scope.location.obj = false;
				$scope.location.bws = true;
			} else {
				$scope.location.obj = true;
				$scope.location.bws = false;
			}
			setTimeout( function(){ $scope.$apply(); } );
		};
		$scope.getAttrsOfCategory = function( catId ) {
			
			return Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"	:	"pawdattributes.GetAttrsOfCategory",
					"CatID"	:	catId
				}
			} ) )
			.then( function( res ){
				if( res.OK ) {
					return res.value;
				} else {
					throw new Error( res.ErrMsg );
				}
			} )
		};
		$scope.changeRFCInputAttributeCat = function() {
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
			return $scope.getAttrsOfCategory( $scope.RFCInputCategoryValue )
			.then( function( res ){
				res =_.sortByAll(res, ['DisplayName']);
				$scope.RFCInputAttributes = res;
				$scope.RFCInputAttributeValue = null;
			} )
			.caught( function( err ) {
				setTimeout( function() {
					alert( err.message );
				}, 200 );
			} )
			.finally( function() {
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
				setTimeout( function(){ $scope.$apply(); } );
			})
		};
		$scope.initRFCInputAttributeValue = function() {
			if( $scope.RFCInputCategoryValue ){
				return $scope.getAttrsOfCategory( $scope.RFCInputCategoryValue )
				.then( function( res ){
					res =_.sortByAll(res, ['DisplayName']);
					$scope.RFCInputAttributes = res;
				} )
				.caught( function( err ) {
					setTimeout( function(){ 
						alert( err.message );
					}, 200 );
				} )
				.finally( function() {
					setTimeout( function(){ $scope.$apply(); } );
				})
			}
		};
		
		$scope.initRFCInputAttributeValue();
	})
};