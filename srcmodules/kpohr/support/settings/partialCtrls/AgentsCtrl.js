app.controller( 'AgentsCtrl', function( $scope, $timeout ) {
	var self = this;
	$scope.isInit = false;
	gv_vars.controllerInstances['AgentsCtrl'] = $scope;
	$scope.gv = gv_vars;
	
	$scope.src9016 = $scope.gv.img + 'kpohr/settings/partial_view/agents/personSynchrAgent.html';
	$scope.src9022 = $scope.gv.img + 'kpohr/settings/partial_view/agents/createPositionFolder.html';
	$scope.src9030 = $scope.gv.img + 'kpohr/settings/partial_view/agents/dictSynchronisation.html';
	$scope.src9073 = $scope.gv.img + 'kpohr/settings/partial_view/agents/incommingSynchronisation.html';
	$scope.src9074 = $scope.gv.img + 'kpohr/settings/partial_view/agents/outgoingSynchronisation.html';
	$scope.src9036 = $scope.gv.img + 'kpohr/settings/partial_view/agents/UpdatePermissionsFromOrgChartChanges.html';
	
	$scope.agents = [{
		"id":9016,
		"name":"Synchronization persons"
	}, {
		"id":9022,
		"name":"Create Position Folders"
	}, {
		"id":9030,
		"name":"Synchronize dictionaries from SAP"
	}, {
		"id":9073,
		"name":"ECM CV Transfer from External Site, incomming folder synchronisation"
	}, {
		"id":9074,
		"name":"ECM CV Transfer from External Site, outgoing folder synchronisation"
	}, {
		"id":9036,
		"name":"Update permissions from OrgChart changes"
	}];
	$scope.agentID = 9016;
	$scope.agentContentSrc = $scope['src' + $scope.agentID ];
	$scope.changeAgent = function() {
		var i;
		$scope.agentContentSrc = $scope['src' + $scope.agentID];
		$timeout( function(){
			$scope.$apply();
			$timeout( function(){
				gv_vars.controllerInstances['A' + $scope.agentID + 'Ctrl'].init();
			}, 100 );
		} );
	};
	$scope.init = function() {
		if( !$scope.isInit ) {
			$scope.isInit = true;
			$timeout( function(){
				gv_vars.controllerInstances['A' + $scope.agentID + 'Ctrl'].init();
				$scope.$apply(); 
			} );
		}
	}
} );