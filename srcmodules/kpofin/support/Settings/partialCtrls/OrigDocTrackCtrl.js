app.controller('OrigDocTrackCtrl', function($scope, $timeout) {
	gvars.controllerInstances['OrigDocTrackCtrl'] = $scope;
	app.controllers['OrigDocTrackCtrl'] = $scope;
	
	var scopeBody = {
		isInit: false,
		tr : gvars.tr,
		existsClassifications: gvars.existsClassifications,
		existsCategories : gvars.existsCategories,
		prepareData: function(obj) {
			obj.FCOrigDocTrackMapID = (obj.FCOrigDocTrackMapID) ? obj.FCOrigDocTrackMapID : null;
			obj.AttrODTDocuments = (obj.AttrODTDocuments) ? obj.AttrODTDocuments : null;
			obj.AttrODTDocType = (obj.AttrODTDocType) ? obj.AttrODTDocType : null;
			obj.WFDocumentsAttributeID = (obj.WFDocumentsAttributeID) ? obj.WFDocumentsAttributeID : null;
			
			obj.AttrODTDocArchiveAccepted = (obj.AttrODTDocArchiveAccepted) ? obj.AttrODTDocArchiveAccepted : null;
			obj.AttrODTInitiator = (obj.AttrODTInitiator) ? obj.AttrODTInitiator : null;
			obj.AttrODTInitiated = (obj.AttrODTInitiated) ? obj.AttrODTInitiated : null;
			
			obj.AttrODTRegistrator = (obj.AttrODTRegistrator) ? obj.AttrODTRegistrator : null;
			obj.AttrODTRegistratorChecked = (obj.AttrODTRegistratorChecked) ? obj.AttrODTRegistratorChecked : null;
			obj.AttrODTArchivist = (obj.AttrODTArchivist) ? obj.AttrODTArchivist : null;
			
			obj.AttrODTArchiveAccepted = (obj.AttrODTArchiveAccepted) ? obj.AttrODTArchiveAccepted : null;
			obj.asyncReportFolderID = (obj.asyncReportFolderID) ? parseInt(obj.asyncReportFolderID) : null;
			
			return obj
		},
		selectOtObject : function(pref, subtype, key, description) {
			return app.controllers.mainCtrl.selectOtObject(pref, subtype, key, description, $scope);
		},
		saveSettings : function(){
			if($scope.settings) {
				
				var newObj = $.extend(true, {}, $scope.settings);
				
				newObj = $scope.prepareData(newObj);
				
				$scope.modalScope.loading("Please, wait.");
				
				return Promise.resolve($.ajax({
					type: "POST",
					url: gvars.url,
					data: {
						"func"	:	"kpofin.saveFCOrigDocTrackSettings",
						"data"	:	JSON.stringify(newObj)
					}
				}))
				.then(function(res){
					if(res.ok) {
						$scope.modalScope.alert("Message", $scope.gv.tr.successfullySaved, "message");
						return null;
					} else {
						throw new Error(res.errMsg);
					}
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					setTimeout(function() { $scope.$apply(); });
				})
			}
		},
		initData : function() {
			$scope.settings = gvars.FCOrigDocTrackSettings;
			$scope.settings = $scope.prepareData($scope.settings);
			return Promise.all([	$scope.getCategoryAttr($scope.settings.CategoryODT)  ])
			.spread(function(cats) {
				$scope.ODTCatattrsData = cats;
				return true;
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
			.finally(function() {
				setTimeout(function() { $scope.$apply(); });
			})
		},
		init : function(){
			if(!$scope.isInit) {
				$scope.isInit = true;
				$scope.initData();
			}
		}
	}
	
	$scope.initInterval = window.setInterval(function() {
		
		if($scope.modalScope && $scope.modalScope.loading) {
			window.clearInterval($scope.initInterval);
			$scope = $.extend($scope, scopeBody);
			$scope.init();
		}
	}, 10);
});