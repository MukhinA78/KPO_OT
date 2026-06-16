var app = angular.module('myApp', ['MavAngularDirectives']);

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
					 'width': '80%',
					 'height': ( newValue.h - 300 ),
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

app.controller( 'customersCtrl', function( $scope, $timeout ) {
	
	$scope.settingsData = [];
	$scope.dictionariesList = [];
	$scope.changed = false;
	$scope.wPopUpWindow = null;
	$scope.modalScope = null;
	
	$scope.addGroupRow = function( setingKey ) {
		var i = 0, setting;
		var rowIsFind = false;
		for( i = 0; i < $scope.settingsData.length; i++ ){
			setting = $scope.settingsData[i];
			if( setting['$$hashKey'] === setingKey ) {
				rowIsFind = true;
				break;
			}
		};
		if( rowIsFind ) {
			setting.groupsData.push( { "groupName" : null, "groupID" : null } );
			$scope.changed = true;
		}
	};
	
	$scope.addSettingsRow = function() {
		$scope.settingsData.push( { "dictionaryID" : null,"groupsData" : [ { "groupName" : null, "groupID" : null } ] } );
		$scope.changed = true;
	};
	
	$scope.deleteSettingsRow = function( key ) {
		var row = _.remove($scope.settingsData, { "$$hashKey":key } );
		$scope.settingsForm.$valid = true;
		$scope.changed = true;
	};
	
	$scope.deleteGroupsRow = function( setingKey, groupKey ){
		var i = 0, setting;
		var rowIsFind = false;
		for( i = 0; i < $scope.settingsData.length; i++ ){
			setting = $scope.settingsData[i];
			if( setting['$$hashKey'] === setingKey ) {
				rowIsFind = true;
				break;
			}
		};
		if( rowIsFind ) {
			var row = _.remove( setting.groupsData, { "$$hashKey":groupKey } );
			$scope.settingsForm.$valid = true;
			$scope.changed = true;
		}
	};
	
	$scope.submitSettings = function() {
		if( $scope.settingsForm.$valid ) {
			$scope.settingsForm.$valid = true;
			var setting, group;
			var i, j;
			// clear no valid data
			var rowIsDeleted = false;
			for( i = $scope.settingsData.length - 1; i>=0; i-- ){
				setting = $scope.settingsData[i];
				if( !setting['dictionaryID'] || setting['groupsData'].length === 0 ){
					rowIsDeleted = true;
					_.remove( $scope.settingsData, function(currentObject) {
						return currentObject.$$hashKey === setting['$$hashKey'];
					});
				}
				if( !rowIsDeleted ){
					for( j = setting.groupsData.length - 1; j>=0; j-- ) {
						group = setting.groupsData[ j ];
						if( !group['groupName'] || !group['groupID'] ) {
							_.remove( setting.groupsData, function(currentObject) {
								return currentObject.$$hashKey === group['$$hashKey'];
							});
						}
					}
				}
				rowIsDeleted = true;
			};
			var newObj = $.extend(true, [], $scope.settingsData );
			// delete $$hashKey
			for( i = newObj.length - 1; i>=0; i-- ) {
				setting = newObj[i]; 
				if( setting ){
					if( setting['$$hashKey'] ) {
						delete setting['$$hashKey'];
					}
				};
				for( j = setting.groupsData.length - 1; j>=0; j-- ) {
					group = setting.groupsData[ j ];
					if( group ){
						if( group['$$hashKey'] ) {
							delete group['$$hashKey'];
						}
					}
				};
			};
			
			$scope.saveData( newObj );
			$scope.changed = false;
		} else {
			$scope.modalScope.alert( translates.message, "There are blank fields on the form.", "error")
		}
	};
	
	$scope.saveData = function( data ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: urlPrefix,
			data: {
				"func"	:	"kpodictionaries.saveAccesGroupForEditDictsContentSettings",
				"data" : JSON.stringify( ( data )? data: [] )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.changed = false;
				setTimeout( function(){ 
					$scope.modalScope.alert( translates.message, translates.successfullySaved );
				}, 200 );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {
			setTimeout( function(){ 
				$scope.modalScope.alert( translates.message, err.message );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			}, 200 );
		} )
	};
	
	$scope.changeDictionaty = function( settingsKey, val ) {
		var i, setting, isDuplicates = false;
		for( i = $scope.settingsData.length - 1; i>=0; i-- ){
			setting = $scope.settingsData[i];
			if( setting.$$hashKey !== settingsKey && setting.dictionaryID === val ){
				isDuplicates = true;
				break;
			}
		}
		if( isDuplicates ) {
			for( i = $scope.settingsData.length - 1; i>=0; i-- ){
				setting = $scope.settingsData[i];
				if( setting.$$hashKey === settingsKey ) {
					$scope.modalScope.alert( translates.message, "The (" + setting.dictionaryID + ") reference is already selected.", "error");
					setting.dictionaryID = null;
				}
			}
		}
	};
	
	$scope.refreshData = function() {
		$timeout(function() {
			$scope.init();
		});
	};
	
	$scope.selectGroup = function( prefix, settingsKey, groupKey ) {
	
		prefix = prefix + "_" + settingsKey + "_" + groupKey;
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + translates.selectGroup + 
					"&NoUsers=TRUE" +
					"&formname=settingsForm" +
					"&fieldprefix=" + prefix, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							var	val		=	$("#" + prefix + "_ID").val(),
								name	=	$("#" + prefix + "_Name").val();
							if( val && name ) {
								_.forEach( $scope.settingsData, function( setting ) {
									if( setting.$$hashKey === settingsKey ){
										_.forEach( setting.groupsData, function( group ) {
											if( group.$$hashKey === groupKey ){
												
												// check duplicates 
												var ch = false;
												_.forEach( setting.groupsData, function( chGroup ) {
													if( chGroup.groupID === val ){
														ch = true;
													}
												});
												if( !ch ){
													group.groupID = val;
													group.groupName = name;
												} else {
													$scope.modalScope.alert( translates.message, "Group (" + name + ") has already been added to the list of permissions for the (" + setting.dictionaryID + ") dictionary.", "error")
												}
											}
										} );
									}
								} );
								$scope.dataChange = true;
							};
							setTimeout(function(){ $scope.$apply(); });
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch ( e ) {
						$scope.modalScope.alert( translates.message, e.message, "error");
					}
					wPopUpWindow = null;
				}, 300 );
			}
		} else {
			$scope.modalScope.alert( translates.message, "Window already open.", "message")
		}
	};
	
	$scope.getSettings = function(){
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: urlPrefix,
			data: {
				"func"	:	"kpodictionaries.getAccesGroupForEditDictsContentSettings"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return ( res.data ) ? res.data : [];
			} else {
				return [];
			}
		} )
	};
	
	$scope.getDictionaries = function(){
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: urlPrefix,
			data: {
				"func"	:	"kpodictionaries.getDictionaries"
			}
		}) )
		.then( function( res ){
			return res;
		} )
	};
	
	$scope.init = function() {
		$scope.changed = false;
		$scope.modalScope.loading( "Waiting..." );
		return Promise.all( [ $scope.getSettings(), $scope.getDictionaries() ] )
		.spread( function( settings, dictionaries ){
			$scope.settingsData = settings;
			$scope.dictionariesList = dictionaries;
			return null;
		} )	
		.caught( function( err ) {
			setTimeout( function() {
				$scope.modalScope.alert( translates.message, err.message, "error" )
			}, 200 );
		} )
		.finally( function() {
			$scope.modalScope.close();
			setTimeout( function(){ 
				$scope.$apply();
			}, 200 );
		} )
	};
	
	$timeout(function() {
		$scope.init();
	}, 1000 );
});