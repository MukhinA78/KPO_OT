
app.controller('mainCtrl', function($scope, $timeout, $controller, Model, $window) {
	var scopeBody = {
		gv : gv,
		urlPrefix : gv.urlPrefix,
		imgPrefix : gv.imgPrefix,
		nodeID : gv.nodeID,
		model : new Model(),
		tabClick : function(panelId) {
			$timeout(function() {
				var i;
				for (i=0; i < $scope.panelsIds.length; i++) {
					var pan_id = $scope.panelsIds[i];
					if(pan_id !== panelId){
						$("#" + pan_id).removeClass("active");
						$("#c_" + pan_id).addClass("hidden");
					} else {
						$("#" + pan_id ).addClass("active");
						$("#c_" + pan_id).removeClass("hidden");
					}
				};
			}, 20)
		},
		saveData : function() {
			$scope.modalScope.confirm("", "Save changes?", "quest")
			.then( ( res ) => {
				if( res ) {
					$scope.modalScope.loading("Please wait.");
					let a, dataForSave = [], allAttrs = $.extend(true, {}, $scope.gv.categories);
					for(a of Object.keys(allAttrs)) {
						dataForSave.push(allAttrs[a].Children)
					}
					return Promise.map(dataForSave,  function(attrs) {
						return $scope.model.saveAttrsReleaseIgnore(attrs, $scope.nodeID)
					})
					.then((res) => {
						
						$scope.modalScope.alert("Message", "Data successfully saved.", "");
					})
					.caught((err) => {$timeout(() => $scope.modalScope.alert("Message", err.message, "error"), 200);});
				}
			})
		},
		init : function() {
			$scope.panelsIds = [];
			for (const [key, value] of Object.entries($scope.gv.categories)) {
				$scope.panelsIds.push(value.GUID);
			}
		}
	};
	
	$scope.initInterval = window.setInterval(function() {
		
		if($scope.modalScope && $scope.modalScope.loading) {
			
			window.clearInterval($scope.initInterval);
			$scope = $.extend($scope, scopeBody);
			$scope.init();
		}
	}, 10);
	
	var w = angular.element($window);
	
	$scope.getWindowDimensions = function () {
		return {
			'h': w.height(),
			'w': w.width()
		};
	};
	
	$scope.$watch($scope.getWindowDimensions, function (newValue, oldValue) {
		
		$scope.windowHeight = newValue.h;
		$scope.windowWidth = newValue.w;
	}, true);
});