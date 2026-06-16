app.controller( 'PersonelRegisterCtrl', function( $scope, $timeout ) {
	$scope.isInit = false;
	gv_vars.controllerInstances['PersonelRegisterCtrl'] = $scope;
	$scope.existsClassifications = gv_vars.existsClassifications;
	$scope.existsCategories = gv_vars.existsCategories; 
	$scope.tr = gv_vars.tr;
	$scope.gv = gv_vars;
	$scope.attrsData = [];
	$scope.modalScope = null;
	$scope.readPerms = gv_vars.readPerms;
	$scope.writePerms = gv_vars.writePerms;
	$scope.UGRecordModel = {'fieldValue':'UGID', 'fieldName':'UGName'};
	
	$scope.savePersonelRegisterSettings = function(){
		$scope.modalScope.loading( "Waiting..." );
		var newObj = $.extend(true, {}, $scope.personnelRegisterSettings );
		var setting;
		for( i = newObj.PermRows.length - 1; i>=0; i-- ) {
			setting = newObj.PermRows[i]; 
			if( setting ){
				if( setting['$$hashKey'] ) {
					delete setting['$$hashKey'];
				}
			};
		}; 
		for( i = newObj.DocTypes.length - 1; i>=0; i-- ) {
			setting = newObj.DocTypes[i]; 
			if( setting ){
				if( setting['$$hashKey'] ) {
					delete setting['$$hashKey'];
				}
			};
		};
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.savePersonelRegisterSettings",
				"data" : JSON.stringify( ( newObj )? newObj : [] )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				setTimeout( function() { 
					$scope.modalScope.alert( "", "Data successfully saved." );
				} );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {
			setTimeout( function() { 
				$scope.modalScope.alert( "Error", err.message );
			} );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			} );
		} )
	};
	
	$scope.callTestSeviceButton = function(){
		var url = $("input[name$='UserService']").val();
		if( !url ){
			$scope.modalScope.alert( "Error", 'Url is undefined.' );
			return
		}
		var personId = $("input[name$='PersonIDTestValue']").val();
		if( !personId ){
			$scope.modalScope.alert( "Error", '<personID> is undefined.' );
			return
		}
		var login = $("input[name$='UserServiceAcountLogin']").val();
		if( !login ){
			$scope.modalScope.alert( "Error", 'Login is undefined.' );
			return
		}
		var password = $("input[name$='UserServiceAcountPassword']").val();
		if( !password ){
			$scope.modalScope.alert( "Error", 'Password is undefined.' );
			return
		}
		url = url.replace(/<personID>/g, personId);
		$("#ajaxloader").show();
		$("#test_result").html('');
		$.ajax	({
			type: "POST",
			url: gv_vars.urlPrefix,
			data: {
				func : 'kpohr.CallTestService',
				url: url,
				login: login,
				password: password
			},
			success: function(response, status, xhr){ 
				$("#ajaxloader").hide();
				if( response.ok ) {
					$("#test_result").html( response.data );
				} else {
					$scope.modalScope.alert( "Error", response.errMsg, "error" );
				}
			},
			error: function (jqXHR, exception) {
				var msg = '';
				if (jqXHR.status === 0) {
					msg = 'Not connect.\n Verify Network.';
				} else if (jqXHR.status == 404) {
					msg = 'Requested page not found. [404]';
				} else if (jqXHR.status == 500) {
					msg = 'Internal Server Error [500].';
				} else if (exception === 'parsererror') {
					msg = 'Requested JSON parse failed.';
				} else if (exception === 'timeout') {
					msg = 'Time out error.';
				} else if (exception === 'abort') {
					msg = 'Ajax request aborted.';
				} else {
					msg = 'Uncaught Error.\n' + jqXHR.responseText;
				}
				$scope.modalScope.alert( "Error", msg, "error" );
				$("#ajaxloader").hide();
			}
	  	});
	};
	
	$scope.addPermRow = function(){
		$scope.personnelRegisterSettings.PermRows.push(
			{
				'Perm_Classif':null,
				'Perm_DocType':null,
				'Perm_Group':null,
				'Perm_Perm':null,
				'$$hashKey': $scope.personnelRegisterSettings.PermRows.length + 1
			} );
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.delRow = function( key ) {
		var row = _.remove( $scope.personnelRegisterSettings.PermRows, { "$$hashKey":key } );
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.check = function(a,b) {
		return !!(a == b )
	};
	
	$scope.getPersonnelRegisterSettings = function() {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getPersonnelRegisterSettings"
			}
		}) )
		.then( function( res ){
			return res.data;
		} )
	};
	
	$scope.getAttrsOfCategory = function( catId ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gv_vars.urlPrefix,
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
	};
	
	$scope.changeCategory = function() {
		$scope.modalScope.loading( "Waiting..." );
		$scope.getAttrsOfCategory( $scope.personnelRegisterSettings.CategoryID )
		.then( function( data ) {
			$scope.attrsData = data;
			return true
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error") 
		} )
		.finally( function() {
			$scope.modalScope.close();
			setTimeout( function(){ 
				$scope.$apply();
			} );
		} )
	};
	
	$scope.getUsersAndGroups = function( query ) {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url	: gv_vars.urlPrefix,
			data: {
				"func"	:	"kpohr.getUsersAndGroups",
				"query" : 	query
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return res.data;
			} else {
				return null;
			}
		} );
	};
	
	
	$scope.mySearchCallback = function ( key, query ) {
		var row = _.find( $scope.personnelRegisterSettings.PermRows, { "$$hashKey":key } );
		if( row ) {
			
			return $scope.getUsersAndGroups( query  )
			.then( function( data ){
				return data;
			} )
			.finally( function() {
				setTimeout(function(){ $scope.$apply(); });
			} )
		} else {
			throw new Error("Permission row is undefined.");
		}
	};
	
	$scope.mySearchSelectCallback = function ( key, value, name ) {
		/*
		var item,i = 0, row;
		for( i = 0; i<$scope.personnelRegisterSettings.PermRows.length;i++ ){
			item = $scope.personnelRegisterSettings.PermRows[i];
			if( item.$$hashKey == key ){
				row = item;
				break;
			}
		}
		if( row ){
			for( i = 0; i<$scope.personnelRegisterSettings.PermRows.length;i++ ){
				item = $scope.personnelRegisterSettings.PermRows[i];
				if( item.Perm_Group == value && item.$$hashKey != key ){
					row.UGID = null;
					row.UGName = null;
					var prefix = "User_" + key;
					$("#" + prefix + "_Name").val( null);
					$scope.modalScope.alert( "", "User (" + name + ") has already been added to list.", "error");
				}
			}
		}
		*/
	};
	
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$scope.changed = false;
			$scope.modalScope.loading( "Waiting..." );
			return Promise.all( [ $scope.getPersonnelRegisterSettings()/*, ccc()*/ ] )
			.spread( function( settings/*, ccc*/ ){
				
				$scope.personnelRegisterSettings = settings;
				var i = 0;
				for( i = 0; i<$scope.personnelRegisterSettings.PermRows.length; i++ ) {
					$scope.personnelRegisterSettings.PermRows[i]["$$hashKey"] = i;
				};
				setTimeout( function(){ 
					$scope.$apply();
				} );
				if( $scope.personnelRegisterSettings && $scope.personnelRegisterSettings.CategoryID ) {
					return $scope.getAttrsOfCategory( $scope.personnelRegisterSettings.CategoryID )
					.then( function( data ) {
						$scope.attrsData = data;
						return true
					} )
				} else {
					return null;
				}
			} )	
			.then( function() {
				setTimeout( function(){ 
					$scope.modalScope.close();
				} );
				return null;
			} )
			.caught( function( err ) {
				setTimeout( function() {
					$scope.modalScope.alert( "Error", err.message, "error" )
				} );
			} )
			.finally( function() {
				setTimeout( function(){ 
					$scope.$apply();
				} );
			} )
		}
	}
} );