var app = angular.module('anaplanApp', ['MavAngularDirectives']);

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
app.controller( 'mainCtrl', function( $scope, $timeout ) {
	$scope.gv = gvars;
	$scope.tr = translates;
	$scope.settings = {};
	$scope.wPopUpWindow = null;
	$scope.existsCategories = gvars.existsCategories;
	$scope.existsClassifications = gvars.existsClassifications;
	$scope.existsDictionaries = gvars.existsDictionaries;
	
	$scope.getAttrsOfCategory = function( catId ) {
		if( catId ){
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
					throw new Error( res.errMsg );
				}
			} )
		} else {
			return Promise.resolve( null );
		}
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
	
	$scope.selectOtObject = function( pref, subtype, key ) {
		if( key ){
			pref+=key;
		}
		$scope.isError = false;
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( gvars.url + "?func=ll&objAction=targetBrowse&headerLabel=" + translates.personsFolder + 
					"&selectScreen=%7B"+subtype+"%7D" + 
					"&formname=SettingsForm" + 
					"&fieldprefix=" + pref, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
							window.clearInterval( $scope.eventInterval );
							if( key ){
								var templateItem = _.find( $scope.settings.templates, { "$$hashKey": key } );
								if( templateItem ) {
									templateItem.templateID = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
									templateItem.templateName = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
								}
							} else {
								$scope.settings[pref+'ID'] = (SettingsForm[ pref + '_ID' ])?SettingsForm[ pref + '_ID' ].value:null;
								$scope.settings[pref+'Name'] = (SettingsForm[ pref + '_Path' ])?SettingsForm[ pref + '_Path' ].value:null;
							}
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					}
					catch (e) {
					}
				}, 300);
			}
		} else {
			$scope.modalScope.alert( "Error", "Window already open.", "error");
		}
	};
	
	$scope.addPermRow = function(){
		$scope.settings.permRows.push( { "departmentID" : null, "roleID" : null, "roleName" : null } );
		setTimeout( function(){ $scope.$apply(); } );
	};
	
	$scope.delPermRow = function( key ) {
		var row = _.find( $scope.settings.permRows, { "$$hashKey": key } );
		if( row ) {
			_.remove( $scope.settings.permRows, { "$$hashKey": key } );
			$timeout( function() {
				$scope.$apply();
			} );
		}
	};
	
	$scope.selectGroup = function( key, inArray, varName ) {
		var row = _.find( $scope.settings.permRows, { "$$hashKey": key } );
		if( ( row && inArray ) || ( !row && !inArray ) ) {
			if( !$scope.wPopUpWindow ) {
				var windowWidth = 600,
					windowHeight = 440,
					dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
					dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
					screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
					screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
					leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
					toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
				
				$scope.wPopUpWindow = window.open( $scope.gv.url + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select group" +
						"&NoUsers=TRUE" +
						"&formname=SettingsForm" +
						"&fieldprefix=newGroup_" + key,
						'', 
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				if ( !$scope.eventInterval ) {
					$scope.eventInterval = window.setInterval( function() {
						try {
							if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
								window.clearInterval( $scope.eventInterval );
								//clearInterval( $scope.eventInterval );
								if( inArray ){
									var val, name, obj = _.find( $scope.settings['permRows'], { "$$hashKey" : key } );
									if( obj ) {
										val		=	$("#newGroup_" + key + "_ID").val(),
										name	=	$("#newGroup_" + key + "_Name").val();
										obj["roleID"] = val;
										obj["roleName"] = name;
										setTimeout(function(){ 
											$scope.$apply();
										});
									}
								} else {
									val		=	$("#newGroup_" + key + "_ID").val(),
									name	=	$("#newGroup_" + key + "_Name").val();
									$scope.settings[varName + "ID"] = val;
									$scope.settings[varName + "Name"] = name;
									setTimeout(function(){ 
										$scope.$apply();
									});
								}
								$scope.eventInterval = null;
								$scope.wPopUpWindow = null;
							}
						} catch ( e ) {
							if( console ) {
								console.log( e );
							}
						}
						wPopUpWindow = null;
					}, 300 );
				}
			}
			$timeout( function() {
				$scope.$apply();
			} );
		}
	};
	
	$scope.saveSettings = function(){
		if( $scope.settings ) {
			var item,i;
			
			var newObj = $.extend( true, {}, $scope.settings );
			
			if( newObj && newObj.Year && newObj.Year.AttrsInCategory ) {
				delete( newObj.Year.AttrsInCategory );
			}
			if( newObj && newObj.Revision && newObj.Revision.AttrsInCategory ) {
				delete( newObj.Revision.AttrsInCategory );
			}
			if( newObj && newObj.PackageType && newObj.PackageType.AttrsInCategory ) {
				delete( newObj.PackageType.AttrsInCategory );
			}
			if( newObj && newObj.Department && newObj.Department.AttrsInCategory ) {
				delete( newObj.Department.AttrsInCategory );
			}
			if( newObj && newObj.DocumentTitle && newObj.DocumentTitle.AttrsInCategory ) {
				delete( newObj.DocumentTitle.AttrsInCategory );
			}
			if( newObj && newObj.BugetCategory && newObj.BugetCategory.AttrsInCategory ) {
				delete( newObj.BugetCategory.AttrsInCategory );
			}
			if( newObj && newObj.existsCategories ) {
				delete( newObj.existsCategories );
			}
			if( newObj && newObj.adminGroupID && typeof newObj.adminGroupID == 'string') {
				newObj.adminGroupID = parseInt( newObj.adminGroupID );
			}
			if( newObj && newObj.commonGroupID && typeof newObj.commonGroupID == 'string') {
				newObj.commonGroupID = parseInt( newObj.commonGroupID );
			}
			if( newObj && newObj.existsDictionaries ) {
				delete( newObj.existsDictionaries );
			}
			if( newObj && newObj.departmentDictionary && typeof newObj.departmentDictionary == 'string') {
				newObj.departmentDictionary = parseInt(newObj.departmentDictionary);
			}
			/*
			if( newObj.permRows ) {
				var i = 0;
				for( i = newObj.permRows.length - 1; i >= 0; i-- ) {
					var setting = newObj.permRows[i]; 
					if( setting ){
						if( setting.roleID && typeof setting.roleID == 'string' ){
							setting.roleID = parseInt( setting.roleID )
						}
						if( setting.departmentID && typeof setting.departmentID == 'string' ){
							setting.departmentID = parseInt( setting.departmentID )
						}
						if( setting['$$hashKey'] ) {
							delete setting['$$hashKey'];
						}
					}
				}
			};
			*/
			newObj.rootFolderID = ( newObj.rootFolderID )? parseInt( newObj.rootFolderID ):0;
			$scope.modalScope.loading( "Waiting..." );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpointegration.saveAnaplanSettings",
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
		
		if( Object.keys( $scope.settings ).length == 0 ){
			return true;
		}
		
		$scope.settings.rootFolderID = ( $scope.settings.rootFolderID ) ? $scope.settings.rootFolderID : null;
		$scope.settings.rootFolderName = ( $scope.settings.rootFolderName ) ? $scope.settings.rootFolderName : null;
		
		$scope.settings.Year = ( $scope.settings.Year ) ? $scope.settings.Year : { "CategoryID":null,"AttributeID":null };
		$scope.settings.Revision = ( $scope.settings.Revision ) ? $scope.settings.Revision : { "CategoryID":null,"AttributeID":null };
		$scope.settings.PackageType = ( $scope.settings.PackageType ) ? $scope.settings.PackageType : { "CategoryID":null,"AttributeID":null };
		$scope.settings.Department = ( $scope.settings.Department ) ? $scope.settings.Department : { "CategoryID":null,"AttributeID":null };
		$scope.settings.DocumentTitle = ( $scope.settings.DocumentTitle ) ? $scope.settings.DocumentTitle : { "CategoryID":null,"AttributeID":null };
		$scope.settings.BugetCategory = ( $scope.settings.BugetCategory ) ? $scope.settings.BugetCategory : { "CategoryID":null,"AttributeID":null };
		
		$scope.settings.departmentDictionary = ( $scope.settings.departmentDictionary ) ? $scope.settings.departmentDictionary : null;
		
		$scope.modalScope.loading( "Waiting..." );
		return Promise.all( [	$scope.getAttrsOfCategory( $scope.settings.Year.CategoryID ),
								$scope.getAttrsOfCategory( $scope.settings.Revision.CategoryID ),
								$scope.getAttrsOfCategory( $scope.settings.PackageType.CategoryID ), 
								$scope.getAttrsOfCategory( $scope.settings.Department.CategoryID ),
								$scope.getAttrsOfCategory( $scope.settings.DocumentTitle.CategoryID ),
								$scope.getAttrsOfCategory( $scope.settings.BugetCategory.CategoryID )] )
		.spread( function(	YearAttributes,
							RevisionAttributes,
							PackageTypeAttributes, 
							DepartmentAttributes,
							DocumentTitleAttributes,
							BugetCategoryAttributes) {
			$scope.settings.Year.AttrsInCategory = YearAttributes;
			$scope.settings.Revision.AttrsInCategory = RevisionAttributes;
			$scope.settings.PackageType.AttrsInCategory = PackageTypeAttributes;
			$scope.settings.Department.AttrsInCategory = DepartmentAttributes;
			$scope.settings.DocumentTitle.AttrsInCategory = DocumentTitleAttributes;
			$scope.settings.BugetCategory.AttrsInCategory = BugetCategoryAttributes;
			$scope.settings.permRows = ( $scope.settings.permRows && $scope.settings.permRows.length > 0 ) ? $scope.settings.permRows : [];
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
	};
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} )
