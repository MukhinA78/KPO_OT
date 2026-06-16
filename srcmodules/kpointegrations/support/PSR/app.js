var app = angular.module('psrApp', ['MavAngularDirectives']);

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
					'height': ( newValue.h - 275 ),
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

app.directive('datacontent', function ($window) {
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
					'height': ( newValue.h - 355 ),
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

app.controller( 'mainCtrl', function( $scope, $timeout ) {
	
	$scope.gv = gvars;
	$scope.tr = translates;
	$scope.existsCategories = gvars.existsCategories;
	$scope.settings = [];
	
	$scope.getEmptyRow = function(){
		return {
			category:null,
			prAttrId:null,
			attrList:null
		}
	};
	$scope.addNewRule = function() {
		$scope.settings.push( $scope.getEmptyRow() );
		$timeout( function() {
			$scope.$apply();
		} );
	};		
	$scope.delMapRow = function(key) {
		var row = _.remove( $scope.settings, { "$$hashKey":key } );
		setTimeout( function(){ 
			$scope.$apply();
		} )
	};
	$scope.init = function() {	
		$scope.settings = gvars.psrSettings;
		setTimeout( function() { $scope.$apply(); } );
	};
	
	$scope.validate = function(settings){		
		var i, j;
		
		if( settings ) {
			for( i = 0; i < settings.length; i++ ){
				
				if (!settings[i].category){
					$scope.modalScope.alert( "Error", translates.CategoryNotSpecify, "error");
					return false;
				}
				
				if (!settings[i].prAttrId){
					$scope.modalScope.alert( "Error", translates.PRAttrIdNotSpecify, "error");
					return false;
				}
				
				if (!$scope.isNumeric(settings[i].prAttrId)){
					$scope.modalScope.alert( "Error", translates.PRAttrIdNotPosInt + ": " + settings[i].prAttrId, "error");					
					return false;
				}
				else{
					settings[i].prAttrId = parseInt(settings[i].prAttrId);
				}

				if (!settings[i].attrList){
					$scope.modalScope.alert( "Error", translates.AttrListNotSpecify + ": " + settings[i].attrList, "error");
					return false;
				}
				
				if (settings[i].attrList){					
					var items = settings[i].attrList.split(',');
					for( j = 0; j < items.length; j++ ){
						if (!$scope.isNumeric(items[j])){
							$scope.modalScope.alert( "Error", translates.ArrListInvalidFormat + ": " + settings[i].attrList, "error");					
							return false;							
						}
					}
				}
			}
		}
		
		return true;
	};
		
	$scope.isNumeric = function(value) {
        return /^\d+$/.test(value);
    }
	
	$scope.saveSettings = function(){

		var newObj = $.extend( true, [], $scope.settings );
		
		if( $scope.validate(newObj)) {
			
			$scope.modalScope.loading( "Please, wait." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpointegration.SavePsrSettings",
					"data"	:	JSON.stringify( newObj )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", translates.SuccessfullySaved, "message");
					return null;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	};
		
	$timeout(function() {
		$scope.$watch('modalScope', function() {
			if( $scope.modalScope ) {
				$scope.init();
			}
		} )
	});
});
