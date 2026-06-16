app.controller( 'ReasignLicenceCtrl', function( $scope, $timeout ) {
	gv.controllerInstances['ReasignLicenceCtrl'] = $scope;
	app.controllers['ReasignLicenceCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		isActive: true,
		data : {
			licenses : [],
			managedUsers :[],
			dataForSave : {
				menagedLicence: null
			}
		},
		newUser : {
			newUserID : null,
			newUserName : null
		},
		prepareData : function( obj ) {
			let usersInfo = [];
			for( u of $scope.data.managedUsers ) {
				
				usersInfo.push( { "id" : u.id, "notDeleted" : u.notDeleted } )
			}
			obj[ 'usersInfo' ] = usersInfo;
			return obj;
		},
		save : function() {
			if( $scope.data.dataForSave ) {
				
				var newObj = $.extend( true, {}, $scope.data.dataForSave );
				
				newObj = $scope.prepareData( newObj );
				
				$scope.modalScope.loading( "Please, wait." );
				
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"kpobrava.saveReasignSettings",
						"data"	:	JSON.stringify( newObj )
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						$scope.modalScope.alert( "Message", "Settings successpylly saved.", "message");
						return null;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		},
		getUsersByLicenseID : function( licID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"kpobrava.getUsersByLicenseID",
					"LicID"	:	licID
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		selectUser : function( key, inArray, varName ) {
			return app.controllers.mainCtrl.selectUser( key, inArray, varName, $scope, $scope.addUserProcess )
		},
		addUser : function( key, inArray, varName ) {
			$scope.selectUser( key, inArray, varName )
		},
		addUserProcess : function() {
			let val = $("#newUser_BRAVA_ID").val();
			$scope.modalScope.loading( "Please, wait." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"kpobrava.addUserToBravaUsers",
					"userID" : val
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					
					$("#newUser_BRAVA_ID").val( null );
					$scope.isInit = false;
					$scope.init();
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		deleteUser : function( id ) {
			$scope.modalScope.loading( "Please, wait." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"kpobrava.delUserFromBravaUsers",
					"userID" : id
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					
					$scope.isInit = false;
					$scope.init();
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		changeLicense: function( license ) {
			$scope.modalScope.loading( "Please, wait." );
			return $scope.getUsersByLicenseID( license )
			.then( function( users ){
				
				var lRow =_.find( $scope.data.licenses, item => item.Name == license );
				if( lRow ) {
					
					$scope.data.dataForSave['Seats'] = lRow.Seats;
				}
				$scope.data.managedUsers = users;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				$timeout( () => $scope.$apply() );
			} )
		},
		initData : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"kpobrava.getReasignLicenseData"
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					return Promise.resolve( res.data );
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		init : function() {
			if( !$scope.isInit && $scope.isActive ) {
				$scope.isInit = true;
				$scope.modalScope.loading( "Please, wait." );
				$scope.initData()
				.then( function( data ) {
					
					$scope.data.dataForSave = data.data;
					$scope.data.dataForSave.menagedLicence = data.data.menagedLicence;
					$scope.data.licenses = data.data.licenses;
					$scope.data.managedUsers = data.data.managedUsers;
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					$timeout( () => $scope.$apply() );
				} )
			}
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} )