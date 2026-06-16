app.controller( 'AgentsCtrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	gvars.controllerInstances['AgentsCtrl'] = $scope;
	$scope.gv = gvars; 
	
	$scope.src9031 = $scope.gv.img + 'kpofin/settings/partialViews/agents/InvoicesToUser.html';
	$scope.src9032 = $scope.gv.img + 'kpofin/settings/partialViews/agents/FillClearAndArchivedDate.html';
	$scope.src9037 = $scope.gv.img + 'kpofin/settings/partialViews/agents/ClearAsyncReports.html';
	
	$scope.agents = [ {
		"id":9031,
		"name":"Invoices to User"
	}, {
		"id":9032,
		"name":"Fill clear and archived date"
	},{
		"id":9037,
		"name":"Clear async reports"
	}];
	$scope.agentID = 9031;
	$scope.agentContentSrc = $scope['src' + $scope.agentID ];
	$scope.changeAgent = function() {
		var i;
		$scope.agentContentSrc = $scope['src' + $scope.agentID];
		$timeout( function(){
			$scope.$apply();
			$timeout( function(){
				gvars.controllerInstances['A' + $scope.agentID + 'Ctrl'].init();
			}, 100 );
		} );
	};
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$timeout( function(){
				gvars.controllerInstances['A' + $scope.agentID + 'Ctrl'].init();
				$scope.$apply(); 
			} );
		}
	}
} );