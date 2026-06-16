app.controller('CommonSettingsCtrl', function($scope, $timeout) {
	gv.controllerInstances['CommonSettingsCtrl'] = $scope;
	app.controllers['CommonSettingsCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		tr : gv.tr,
		gv : gv,
		existsCategories : gv.existsCategories,
		existsDictionaries : gv.existsDictionaries,
		existsClassifications: gv.existsClassifications,
		allInvoiceStatuses: gv.allInvoiceStatuses,
		isActive: (gv.isAdmin) ? true : false,
		settings:{
			rules:[]
		},
		prepareData: (obj) => {
			for (rule of obj.rules) {
				delete rule['$$hashKey'];
				for (group of rule.groups) {
					delete group['$$hashKey']
				}
			}
			return obj
		},
		selectOtObject : (pref, subtype, key, description, rootID) => {
			return app.controllers.mainCtrl.selectOtObject(pref, subtype, key, description, $scope);
		},
		selectGroup : function(key, inArray, varName, obj, objectKey) {
			return app.controllers.mainCtrl.selectGroup(key, inArray, varName, $scope, obj, objectKey)
		},
		addRule: () => {
			$scope.settings.rules.push({
				ClassificationID:null,
				groups:[]
			});
		},
		addNewGroup: (rowKey) => {
			var row =_.find( $scope.settings.rules, item => item.$$hashKey == rowKey );
			if (row) {
				row.groups.push({
					GroupName:"",
					GroupID:null
				});
			}
		},
		deleteGtoup: (ruleKey, groupKey) => {
			var rule =_.find( $scope.settings.rules, item => item.$$hashKey == ruleKey );
			if (rule){
				var group = _.find( rule.groups, item => item.$$hashKey == groupKey );
				if(group) {
					_.remove( rule.groups, { "$$hashKey":groupKey } );
				}
			}
		},
		deleteRule: (ruleKey) => {
			var rule =_.find( $scope.settings.rules, item => item.$$hashKey == ruleKey );
			if (rule){
				_.remove( $scope.settings.rules, { "$$hashKey":ruleKey } );
			}
		},
		saveSettings : () => {
			if($scope.settings) {
				
				var newObj = $.extend(true, {}, $scope.settings);
				
				newObj = $scope.prepareData(newObj);
				
				$scope.modalScope.loading("Please, wait.");
				
				return Promise.resolve($.ajax({
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"categoryeditor.saveCommonSettings",
						"data"	:	JSON.stringify(newObj)
					}
				}))
				.then(function(res){
					if(res.ok) {
						
						$scope.modalScope.alert("Message", "Settings successpylly saved.", "message");
						return null;
					} else {
						
						throw new Error(res.errMsg);
					}
				})
				.caught(function(err) {
					
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					$timeout(() => $scope.$apply());
				})
			}
		},
		init : () => {
			if(!$scope.isInit && $scope.isActive) {
				
				$scope.isInit = true;
				$scope.modalScope.loading("Please, wait.");
				$scope.initData()
				.then(function(data){
					
					$scope.settings = data;
					if (!$scope.settings) {
						$scope.settings = {rules:[]};
					}
					$scope.modalScope.close();
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					$timeout(() => $scope.$apply());
				})
			}
		},
		initData : () => {
			
			return Promise.resolve($.ajax({
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"categoryeditor.getCommonSettings"
				}
			}))
			.then(function(res){
				if(res.ok) {
					return Promise.resolve(res.data);
				} else {
					throw new Error(res.errMsg);
				}
			})
		}
	}
	
	$scope.initInterval = window.setInterval(function() {
		
		if($scope.modalScope && $scope.modalScope.loading) {
			window.clearInterval($scope.initInterval);
			$scope = $.extend($scope, scopeBody);
			$scope.init();
		}
	}, 10);
})