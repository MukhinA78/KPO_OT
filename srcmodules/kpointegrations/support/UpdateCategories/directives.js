app.directive('maincontent', function ($window) {
	
	return (scope, element) => {
		
		var w = angular.element($window);
		scope.getWindowDimensions = () => {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		
		scope.$watch(scope.getWindowDimensions, (newValue, oldValue) => {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = () => {
				 return {
					 'width': (newValue.w - 25),
					 'height': (newValue.h - 270),
				 };
			};
		}, true);
		
		w.bind('resize', () => scope.$apply());
		w.bind("load", (e) => scope.$apply());
	};
})
.directive("historyDialog", ["$compile", "$timeout", function ($compile, $timeout) {
	 return {
		restrict: 'E',
		replace: true,
		scope: {
			directiveScope:"="
		},
		templateUrl: "../img/kpointegrations/UpdateCategories/views/history_dialog.html",
		link: (scope, element, attrs, controller) => {
			scope.types = {'message':'message', 'error':'error', 'quest':'quest', 'loading':'loading', 'warning':'warning', 'info':'info'};
			scope.firstshow = true;
			scope.directiveScope = scope;
			scope.isLoading = false;
			scope.controller = scope.$parent.controller;
			scope.currentPage = 1;
			scope.pageCount = 1;
			
			scope.randomInt = () => {
				return Math.floor(Math.random() * 1000000);
			};
			scope.id = "modal_" + scope.randomInt().toString() + "_" + (new Date().getTime()).toString();
			
			scope.rebuldCurrentPage = function() {
				
				scope.isLoading = true;
				$timeout(() => scope.$apply());
				
				return scope.controller.getLogData(scope.currentPage, 20, (scope.filterStatusValue != undefined)?scope.filterStatusValue.toString():undefined)
				.then(function(data) {
					
					scope.countRecords = data.totalCount;
					scope.currentPage = data.currentPage;
					scope.pageCount = data.pageCount;
					scope.pageOfStr = scope.currentPage + "/" + scope.pageCount;
					scope.pageData = data.data;
					
					scope.isLoading = false;
					$timeout(() => scope.$apply());
					return true;
				})
				.finally(function() {
					
					scope.isLoading = false;
					$timeout(() => scope.$apply());
				})	
			};
			
			scope.prevPage = function(){
				if(scope.currentPage > 1){
					scope.currentPage = scope.currentPage - 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.nextPage = function(){
				if(scope.currentPage < scope.pageCount){
					scope.currentPage = scope.currentPage + 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.firstPage = function(){
				if(scope.currentPage != 1){
					scope.currentPage = 1;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.lastPage = () => {
				if(scope.currentPage != scope.pageCount){
					scope.currentPage = scope.pageCount;
					scope.rebuldCurrentPage()
				}
			};
			
			scope.refresh = () => {
				
				scope.rebuldCurrentPage();
			}
			
			scope.filterStatusChange = (val) => {
				
				scope.isLoading = true;
				return scope.controller.getLogData(scope.currentPage, 20, val)
				.then((data) => {
					
					scope.filterStatusValue = parseInt(val);
					scope.isLoading = false;
					scope.countRecords = data.totalCount;
					scope.currentPage = data.currentPage;
					scope.pageCount = data.pageCount;
					scope.pageOfStr = scope.currentPage + "/" + scope.pageCount;
					scope.pageData = data.data;
					$timeout(() => scope.$apply());
				})
				.caught(function(err) {
					
					console.log(err.message);
				})
			};
			
			scope.closeBeheviour = () => {
				
				scope.isLoading = false;
				$timeout(() => scope.$apply());
				
				scope.modMsgDialog	= document.getElementById(scope.id);
				scope.$parent.modalScope.close();
				return new Promise((resolve_fnc, reject) => {
					
					scope.modMsgDialog.addEventListener('click', function handleButtonClicks(e) {
						if (e.target.name != 'closeBtn') {
							return;
						}
						scope.modMsgDialog.removeEventListener('click', handleButtonClicks);
						scope.close();
						if (
							e.target.id === scope.id.toString() + '_okButton' ||
							e.target.id === scope.id.toString() + '_okButtonImg') {
							resolve_fnc(true);
						} else {
							resolve_fnc(false);
						}
					});
				});
			};
			scope.show = () => {
				scope.title = "Log Data";
				scope.message = "";
				
				$("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeIn(1);
				if(scope.firstshow){
					$("#" + scope.id + '_popup').draggable({ handle:"#" + scope.id + '_header' });
				}
				$timeout(() => scope.$apply());
				
				$timeout(() => {
					
					scope.isLoading = true;
					return scope.controller.getLogData(scope.currentPage, 20, (scope.filterStatusValue != undefined)?scope.filterStatusValue.toString():undefined)
					.then((data) => {
						
						scope.countRecords = data.totalCount;
						scope.currentPage = data.currentPage;
						scope.pageCount = data.pageCount;
						scope.pageOfStr = scope.currentPage + "/" + scope.pageCount;
						scope.pageData = data.data;
						
						return scope.closeBeheviour();
					})
					.caught(function(err) {
						scope.close();
						$timeout(() => scope.$parent.modalScope.alert("Error",err.responseJSON.error, "error"));
						return scope.closeBeheviour();
					})
				}, 200);
			};
			
			scope.close = () => {
				
				$("#" + scope.id).css({ "filter" : "alpha(opacity=80)" }).fadeOut(1);
			};
		}
	}
}]);