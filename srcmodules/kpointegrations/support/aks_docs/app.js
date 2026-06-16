var app = angular.module('aksDocsApp', ['MavAngularDirectives']);
app.makeMask = function ( nMask, mask ) {
	var outMask = {};
	var n;
	for ( n = 0; n <= ( nMask - 1 ); n++ ){
		if ( ( mask & 1 ) != 0 ) {
			outMask[  n.toString() ] = true;
		}
		mask = mask >> 1;
	}
	return outMask;
};

app.crackMask = function( m ) {
	var	mask = 0;
	_.forIn( m, function( val, key ) {
		if( val ){
			mask = mask | ( 1 << key );
		}
	});
	if ( mask == 0 ) {
		return { 'ok' : false, 'mask' : mask };
	} else {
		return { 'ok' : true, 'mask' : mask };
	}
};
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
					'height': ( newValue.h - 270 )
				};
			};
		}, true );
		
		w.bind('resize', function () {
		scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	};
});
app.controller( 'mainCtrl', function( $scope, $timeout ) {
	
	$scope.tr = translates;
	$scope.settings = {};
	$scope.wPopUpWindow = null;
	$scope.existsCategories = gvars.existsCategories;
	$scope.existsClassifications = gvars.existsClassifications;
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"	:	"sscommon.getAttrsOfCategory",
				'CatID'	:	catId
			}
		} ) )
		.then( function( res ) {
			if( res.OK ) {
				var attrsList = res.value;
				return attrsList;
			} else {
				return [];
			}
		} )
	};
	
	$scope.getDictionaryFields = function( catId, attrId ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"	:	"kpointegration.getDictionaryFilelds",
				'CatID'	:	catId,
				'AttrID':	attrId
			}
		} ) )
		.then( function( res ) {
			if( res.OK ) {
				var dictFields = res.value;
				return dictFields;
			} else {
				return []
			}
		} )
	};
	
	$scope.changeAttribute = function( key, changeField ) {
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getDictionaryFields( $scope.settings[key].CategoryID, $scope.settings[key].AttributeID )
		.then( function( data ) {	
			$scope.settings[key].DictionaryFields = data;
			$scope.modalScope.close();
			return true;
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	
	$scope.changeCategory = function( key, changeField ) {
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getAttrsOfCategory( $scope.settings[key].CategoryID )
		.then( function( data ) {		
			$scope.settings[key].AttrsInCategory = data;
			$scope.modalScope.close();
			return true;
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); } );
		} )
	};
	
	$scope.saveSettings = function(){
		if( $scope.settings ) {
			//$scope.modalScope.loading( "Waiting..." );
			// delete  incorrect data
			// if into table "templates" exist partialy fill rows, then them do not save.
			var item,i;
			
			var newObj = $.extend( true, {}, $scope.settings );
			
			if( newObj && newObj.DocumentOwner && newObj.DocumentOwner.AttrsInCategory ) {
				delete( newObj.DocumentOwner.AttrsInCategory );
			}
			if( newObj && newObj.DocumentOwner && newObj.DocumentOwner.DictionaryFields ) {
				delete( newObj.DocumentOwner.DictionaryFields );
			}
			if( newObj && newObj.existsCategories ) {
				delete( newObj.existsCategories );
			}
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpointegration.saveAksDocsSettings",
					"data"	:	JSON.stringify( newObj )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", translates.successfullySaved, "message");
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
	$scope.init = function() {
		
		$scope.settings = gvars.settings;
		$scope.settings.login = ( $scope.settings.login ) ? $scope.settings.login : null;
		$scope.settings.password = ( $scope.settings.password ) ? $scope.settings.password : null;
		
		$scope.settings.urlOwners = ( $scope.settings.urlOwners ) ? $scope.settings.urlOwners : null;
		$scope.settings.urlManagers = ( $scope.settings.urlManagers ) ? $scope.settings.urlManagers : null;
		
		if( $scope.settings.DocumentOwner ) {
			$scope.modalScope.loading( "Waiting..." );
			var catID = $scope.settings.DocumentOwner['CategoryID'],
				attrID = $scope.settings.DocumentOwner['AttributeID'];
			catID = ( catID ) ? catID : null;
			attrID = ( attrID ) ? attrID : null;
			return Promise.all( [ 	$scope.getAttrsOfCategory( catID ),
									$scope.getDictionaryFields( catID, attrID ) 
							  ] )
			.spread( function( attributes, fields ) {
				$scope.settings.DocumentOwner.AttrsInCategory = attributes;
				$scope.settings.DocumentOwner.DictionaryFields = fields;
			} )
			.then( function() {
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	};
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} )
