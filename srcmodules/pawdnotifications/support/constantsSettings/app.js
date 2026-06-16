var MsgConfirm = function(message, hideb, calback) {
	ssFunc__ShowModalPopUp(500, 'popup_name', messagesObj.warning, message, hideb, calback);
}; 
var app = angular.module('myApp', []);
app.controller('settingsCtrl', function($scope, $http, $q ) {
	
	//$scope[valueFolderModel] = settings.attachmentsFolderID;
	$scope.constants = settings.Constants;
	$scope.existsClassifications = existsClassifications;
	$scope.categoriesList = categoriesList;
	var json = JSON.stringify( $scope.appdata, function( key, value ) {
		if( key === "$$hashKey" ) {
			return undefined;
		}
		
		return value;
	});
	if( $scope.constants ) {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		Promise.map( Object.keys( $scope.constants ), function( item ){
			
			if( $scope.constants[item].type === 'attribute' && $scope.constants[item].value.CategoryID ) {
				return $scope.getAttrsOfCategory( $scope.constants[item].value.CategoryID )
				.then( function( res ) {
					$scope.constants[item]["attributeList"] = res;
					return $scope.constants[item]
				} )
			} else {
				return $scope.constants[item]
			}
		} )
		.then( function( res ) {
			
		} )
		.caught( function( err ) {
			console.log( "Error !!! ", err.message )
		} )
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		} );
	}
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( jQ.ajax({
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
	$scope.categoryChange = function( cat, row ) {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		return $scope.getAttrsOfCategory( cat)
		.then( function( res ){
			res =_.sortByAll(res, ['DisplayName']);
			row['attributeList'] = res;
		} )
		.caught( function( err ) {
			alert( err.message );
		} )
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		} );
	};
	
	$scope.deleteSettings = function() {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdnotificationsadmin.deleteConstantsSettings"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				window.location.reload();
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			alert( messagesObj.error + ':' + err.message );
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		});
	};
	
	$scope.saveSettings = function() {
		var savedSettings = angular.copy( $scope.constants );
		_.forEach( savedSettings, function( val ) {
			if( val['$$hashKey'] ) {
				delete val['$$hashKey']
			}
			if( val['attributeList'] ) {
				delete val['attributeList']
			}
			if( val['value'] && typeof val['value']  === 'string' ) {
				val['value'] = parseInt( val['value'], 10 );
			}
		} );
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		Promise.resolve( jQ.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pawdnotificationsadmin.saveConstantsSettings",
				'settings'	:	JSON.stringify( savedSettings )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				window.location.reload();
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			alert( messagesObj.error + ':' + err.message );
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		});
	}
});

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
					 'width': (newValue.w - 25)
				 };
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	}
});