app.controller('mainCtrl', function($scope, $timeout, Utils, Controller) {
	
	$scope.gv = gv;
	$scope.controller = new Controller($scope);
	$scope.utils = new Utils($scope);
	
	jQuery.extend($scope, {
		
		modalScope: null,
		historyScope: null,
		data: $scope.gv.data,
		iter: 0,
		count: $scope.gv.count,
		readyCount: 0,
		groupArray: [],
		sqlQuery: $scope.utils.Base64.decode($scope.gv.response.query),
		countDocuments: $scope.gv.count,
		SubType: $scope.gv.response.subType,
		parentID: $scope.gv.response.parentID,
		queueDescription: "",
		harvesterSettings: $scope.gv.harvesterSettings,
		actionType: "Update",
		attributes: [],
		harvesterSettings: $scope.gv.harvesterSettings,
		actionWithCallBacks:false,
		
		showLog: () => {
			
			$scope.historyScope.show();
		},
		
		deleteAttrRow : (key) => {
			
			_.remove($scope.attributes, { $$hashKey: key });
			$timeout(() => {$scope.$apply();});
			console.log(key)
		},
		
		addAttributeValue: () => {
			
			$scope.attributes.push({
				"CatID":null,
				"AttrID":null,
				"AttrType":"Integer",
				"AttrValue":null
			})
		},
		
		buildAttrsData: () => {
			
			var i, attr, res = {}; 
			for (i = 0; i< $scope.attributes.length; i++) {
				
				attr = $scope.attributes[i];
				if(attr.CatID && attr.AttrID && !res[attr.CatID]) {
					
					res[attr.CatID] = {};
				}
				if(attr.CatID && attr.AttrID && 
					res[attr.CatID] && 
					!res[attr.CatID][attr.AttrID]) {
					
					res[attr.CatID][attr.AttrID] = {"type": attr.AttrType, "value": (attr.AttrValue)?attr.AttrValue:null};
				}
			}
			return res
		},
		
		clickTypeAction: () => {
			
		},
		
		clickActionWithCallBacks: () => {
					
		},
		
		changeQuery: () => {
			
			$scope.count = 0;
			$timeout(() => {$scope.$apply();});
		},
		
		refresh: () => {
			
			return $scope.controller.saveState($scope.actionType, $scope.actionWithCallBacks, JSON.stringify($scope.attributes), $scope.sqlQuery)
			.then(() => {
				
				var sqlCodeData = $scope.utils.Base64.encode($scope.sqlQuery);
				$scope.modalScope.loading("Waiting...");
				return $scope.controller.refresh(
					($scope.parentID)?$scope.parentID:0,
					($scope.SubType)?$scope.SubType:-1,
					sqlCodeData)
				.then((res) => {
					
					if(res.ok) {
						
						$scope.data = res.dataForUpdate;
						$scope.count = res.count;
						$scope.readyCount = 0;
						$timeout(() => {$scope.$apply();});
						$scope.modalScope.close();
					} else {
						
						if(res.errMsg) {
							
							throw new Error(res.errMsg);
						}
					}
				})
			})
			.caught(function(err) {
				
				$scope.modalScope.alert("Error",err.message, "error");
			})
		},
		
		clearBuffer: () => {
			
			$scope.modalScope.loading("Waiting...");
			return $scope.controller.clearBuffer()
			.then((res) => {
				
				if(res.ok) {
					
					$scope.modalScope.alert("","Buffer cleared.", "message");
					$scope.data = [];
					$scope.count = 0
					$scope.readyCount = 0;
					$timeout(() => {$scope.$apply();});
				} else {
					if(res.errMsg) {
						
						throw new Error(res.errMsg);
					}
				}
			})
			.caught((err) => $scope.modalScope.alert("Error",err.message, "error"))
		},
		
		updateMapCell: (data, iter) => {
			
			var strData = JSON.stringify(data[iter]);
			strData = strData.replace(/\[/g, '{');
			strData = strData.replace(/]/g, '}');
			return $scope.controller.updateMapCell(strData, $scope.actionType, $scope.actionWithCallBacks, JSON.stringify($scope.buildAttrsData()))
			.then((res) => {
				
				if(res.ok) {
					
					$scope.readyCount += data[iter].length;
					$scope.modalScope.loading("Updated " + $scope.readyCount.toString() + " of " + $scope.count.toString() + " documents");
					$timeout(() => {$scope.$apply();});
					iter += 1;
					if(iter < data.length) {
						
						return $scope.updateMapCell(data, iter);
					} else {
						
						return {"ok":true};
					}
				} else {
					
					if(res.errMsg) {
						
						throw new Error(res.errMsg);
					}
				}
			})
		},
		
		update: () => {
			
			return $scope.controller.saveState($scope.actionType, $scope.actionWithCallBacks, JSON.stringify($scope.attributes), $scope.sqlQuery)
			.then(() => {
				
				$scope.modalScope.loading("Updated " + $scope.readyCount.toString() + " of " + $scope.count.toString() + " documents");
				$scope.groupArray = _.chunk($scope.data, ($scope.data.length / 3 + 1));
				
				return Promise.map($scope.groupArray, (data) => {return $scope.updateMapCell(data, 0)})
				.then((res) => {
					
					$scope.modalScope.alert("",  $scope.count.toString() + " documents successfully updated", "message");
					$timeout(() => {$scope.$apply();});
				})
			})
			.caught((err) => $scope.modalScope.alert("Error",err.message, "error"))
		},
		
		updateAsync: () => {
			
			return $scope.controller.saveState($scope.actionType, $scope.actionWithCallBacks, JSON.stringify($scope.attributes), $scope.sqlQuery)
			.then(() => {
				
				if ($scope.count == 0) {
					
					$scope.modalScope.alert("Error","Data validation has not been performed and the number of nodes to modify has not been determined.", "error");
					return;
				}
				
				if (!$scope.queueDescription) {
					
					$scope.modalScope.alert("Error","It is necessary to fill in the parameter, queue description", "error");
					return;
				}
				
				let sql = $scope.sqlQuery;
				let sqlBase64 = $scope.utils.Base64.encode(sql);
				let attributes = $scope.attributes;
				let actionType = $scope.actionType;
				let withCallBacks = $scope.actionWithCallBacks;
				let totalCount = $scope.count;
				let harvesterURL = $scope.harvesterSettings.harvesterURL;
				
				$scope.modalScope.loading("Waiting...");
				return $scope.controller.getHarvesterAdminToken()
				.then(function(token) {
					
					return $scope.controller.startUpdateProcess(sqlBase64, attributes, actionType, withCallBacks, totalCount, $scope.queueDescription, harvesterURL, token)
					.then(function(res) {
						
						if (res.ok) {
							
							$scope.modalScope.alert("",`The process has been successfully launched. Details are in the log files. QUEUEID = ${res.data} `, "message");
						} else {
							
							throw new Error(res.errMsg);
						}
					})
				})
			})
			.caught(function(err) {
				
				$scope.modalScope.alert("Error",err.message, "error");
			})
		},
		
		init: () => {
			
			$scope.modalScope.loading("Waiting...");
			return $scope.controller.getPreviewState()
			.then((res) => {
				if (res.ok) {
					
					let oldState = JSON.parse(res.JSONStr);
					if (oldState.ok) {
						
						$scope.attributes = JSON.parse(oldState.data.attrs);
						$scope.actionType = oldState.data.type;
						$scope.actionWithCallBacks = oldState.data.withCallBacks;
						$scope.sqlQuery = oldState.data.sql;
					}
				}
				
			})
			.finally(() => {
				$scope.modalScope.close();
				$timeout(() => {$scope.$apply();});
			})
		}
	})
	
	$timeout(function() {
		
		$scope.$watch('modalScope', function() {
			
			if ($scope.modalScope) {
				
				$scope.init();
			}
		})
	});
})
