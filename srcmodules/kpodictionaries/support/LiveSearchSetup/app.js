var app = angular.module('mapApp', []);
app.controller('mapCtrl', function( $scope, $http, $q ) {
	$scope.dictionariesData = dictionariesData;
	$scope.currentDictionaryId = null;
	$scope.currentAttrs = [];
	$scope.clearSettings = function(){
		
		if( $scope.currentDictionaryId ) {
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
			return Promise.resolve( jQ.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"		:	"kpodictionaries.ClearDictionaryFieldsForLiveSearch",
					'DictID'	:	$scope.currentDictionaryId
				}
			}) )
			.then( function( res ) {
				if( res.OK ) {
					for( var i = 0; i<res.value.length; i++ ) {
						if(  res.value[i]["isSearch"] ) {
							res.value[i]["isSearch"] = true;
						} else {
							res.value[i]["isSearch"] = false;
						}
						if(  res.value[i]["searchContain"] ) {
							res.value[i]["searchContain"] = true;
						} else {
							res.value[i]["searchContain"] = false;
						}
					}
					$scope.currentAttrs = res.value;
				} else {
					setTimeout( "alert( '" + res.errMsg + "' )", 100 );
				}
			})
			.caught( function( err ) {
				setTimeout( "alert( '" + res.message + "' )", 100 );
			} )
			.finally( function(){
				setTimeout(function(){ $scope.$apply(); });
				$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			} );
		}
	};
	
	$scope.saveSettings = function(){
		if( $scope.currentDictionaryId ) {
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
			return Promise.resolve( jQ.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"		:	"kpodictionaries.SaveDictionaryFieldsForLiveSearch",
					'DictID'	:	$scope.currentDictionaryId,
					'data'		:	'{ "OK":true, "value":' +  JSON.stringify( $scope.currentAttrs ) + "}"
				}
			}) )
			.then( function( res ) {
				if( res.ok ) {
					setTimeout( "alert( '" + res.errMsg + "' )", 100 );
				} else {
					setTimeout( "alert( '" + res.errMsg + "' )", 100 );
				}
			} )
			.caught( function( err ) {
				setTimeout( "alert( '" + res.message + "' )", 100 );
			} )
			.finally( function(){
				setTimeout(function(){ $scope.$apply(); });
				$('#fade_load').css( {'filter' : 'alpha(opacity=80)'} ).fadeOut(1);
			} );
		}
	};
	
	$scope.changeDictionary = function(){
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		return Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"kpodictionaries.GetDictionaryFieldsForLiveSearch",
				'DictID'	:	$scope.currentDictionaryId
			}
		}) )
		.then( function( res ){
			if( res.OK ) {
				for( var i = 0; i<res.value.length; i++ ) {
					if( res.value[i]["isSearch"] ) {
						res.value[i]["isSearch"] = true;
					} else {
						res.value[i]["isSearch"] = false;
					}
					if( res.value[i]["searchContain"] ) {
						res.value[i]["searchContain"] = true;
					} else {
						res.value[i]["searchContain"] = false;
					}
				}
				$scope.currentAttrs = res.value;
			} else {
				setTimeout( "alert( '" + res.errMsg + "' )", 100 );
			}
		} )
		.caught( function( err ) {
			setTimeout( "alert( '" + res.message + "' )", 100 );
		} )
		.finally( function() {
			setTimeout(function(){ $scope.$apply(); });
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		} );
	};
} );