Ext.Loader.setConfig({ enabled: true,
	paths: {
		'app': '/img/ssemailsupport/app'
	}
} );

Ext.require('app.view.EmailTemplateList');

Ext.application({
	name  : 'SSEMailSupport',
	appFolder: '/img/ssemailsupport/app',
	controllers: ['app.controller.EmailTemplates'],
	launch: function () {
		this.headHeight = 250;
		this.getHeight = function(curHeight){
			var minHeight = 50;
			return (curHeight < minHeight)? minHeight: curHeight;
		};
		this.tepmlatesForm = Ext.widget('EmailTemplateList', {
			width : '100%',
			height: this.getHeight(Ext.getBody().getViewSize().height - this.headHeight),
			renderTo: 'viewport-id',
			layout: 'fit'
		} );
	}
} );