( function( $ ) {
	var attrEditApp = angular.module( 'attrEditApp', ["MavAngularDirectives"] );
	
	attrEditApp.controller('attrEditCtrl', function( $scope, $timeout ) {
		$scope.changeAllInvClass = false;
		$scope.changeAllInaClass = false;
		$scope.data = {
			settingsRoleIsActive: false,
			settingsClassIsActive: false,
			roleSettings: [],
			classSettings: [],
			existClass:[]
		};
		
		$scope.addRole = function() {
			$scope.data.roleSettings.push( {"roleName":"","roleId":null, "isInvisible":true, "isInavailable":true } );
			$scope.settingsRoleChange();
		};
		
		$scope.selectRole = function( id, formName, urlPrefix, header, key ) {
			var w = window.open(	urlPrefix + 
									"?func=user.SelectUserDlg&DisplayUserName&NoUsers=TRUE&formname=" + formName + 
									"&title=" + header + "&fieldprefix=role_" + id, '', 'height=440,width=600,resizable=yes,scrollbars=yes,menubar=no');
			var timer = setInterval( function() {
				if( w.closed ) {
					clearInterval(timer);
					var element, value = $('#role_'+id+'_ID').val();
					var checkContent = _.find($scope.data.roleSettings, { 'roleId': parseInt( value, 10) } );
					if( !checkContent ) {
						element = _.find($scope.data.roleSettings, { '$$hashKey': key });
						element.roleId = parseInt( value, 10 );
						element.roleName = $('#role_'+id+'_Name').val();
						$scope.settingsRoleChange();
					} else {
						$('#role_'+id+'_ID').val( null );
						 $('#role_'+id+'_Name').val( '' );
					}
				}
			}, 300);
		};
		
		$scope.settingsRoleChange = function() {
			var buf =[];
			_.forEach( $scope.data.roleSettings, function( val ) {
				if( val.roleId ) {
					if( val['$$hashKey'] ) {
						delete val['$$hashKey']
					}
					buf.push( val );
				}
			})
			$('#settingsForRoles').val( JSON.stringify( buf ) );
		};
		
		$scope.deleteRole = function( key ) {
			var element = _.remove($scope.data.roleSettings, { '$$hashKey': key });
			$scope.settingsRoleChange();
		};
		
		$scope.settingsClassChange = function() {
			$scope.data.classSettings = [];
			_.forEach( $scope.data.existClass, function( val ) {
				if( val.isInvisible || val.isInavailable ) {
					if( val['$$hashKey'] ) {
						delete val['$$hashKey']
					}
					$scope.data.classSettings.push( val );
				}
			})
			$('#settingsForClass').val( JSON.stringify( $scope.data.classSettings ) );
		};
		
		$scope.changeAllInvisibleClass = function() {
			_.forEach( $scope.data.existClass, function( val ) {
				val.isInvisible = $scope.changeAllInvClass
			});
			$scope.settingsClassChange();
		};
		
		$scope.changeAllInavailableClass = function() {
			_.forEach( $scope.data.existClass, function( val ) {
				val.isInavailable = $scope.changeAllInaClass
			});
			$scope.settingsClassChange();
		};
		
		$scope.getClassificationsList = function() {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: urlPrefix,
				data: {
					"func"	:	"pawdattributes.getClassificationsList"
				}
			}) )
			.then( function( res ){
				return res;
			} )
		};
		
		$scope.init = function() {
			$scope.isError = false;
			$scope.modalScope.loading( "Waiting...");
			$scope.getClassificationsList()
			.then( function( res ){
				if( res.ok ) {
					_.forEach( res.value, function( val ) {
						if( val.value ) {
							var inv = false, ina = false;
							if( initData.classSettings ) {
								_.forEach( initData.classSettings, function( dat ) {
									if( dat && dat.classId === val.value ) {
										inv = dat.isInvisible;
										ina = dat.isInavailable;
										_.remove( initData.classSettings, dat );
										return;
									}
								});
							}
							$scope.data.existClass.push( {"className":val.name,"classId":val.value, "isInvisible":inv, "isInavailable":ina });
						}
					});
					$scope.data.settingsRoleIsActive = ( initData.settingsRoleIsActive ) ? initData.settingsRoleIsActive : false;
					$scope.data.settingsClassIsActive = ( initData.settingsClassIsActive ) ? initData.settingsClassIsActive : false;
					$scope.data.roleSettings = ( initData.roleSettings ) ? initData.roleSettings : [];
				} else {
					throw new Error( res.errMsg )
				}
			} )
			.caught( function( err ){
				$scope.isError = true;
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$scope.settingsClassChange();
				$scope.settingsRoleChange();
				if( !$scope.isError ) {
					$scope.modalScope.close();
				}
				setTimeout( function(){ $scope.$apply(); } );
			});
		};
		
		$scope.initInterval = window.setInterval( function() {
			
			if( $scope.modalScope && $scope.modalScope.loading ) {
				window.clearInterval( $scope.initInterval );
				$scope.init();
			}
		}, 10 );
	});
} )( NEW_JQUERY )