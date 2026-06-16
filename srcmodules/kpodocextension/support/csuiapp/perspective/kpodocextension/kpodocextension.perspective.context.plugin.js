csui.define(['csui/lib/jquery',
    'csui/lib/underscore',
    'csui/utils/contexts/factories/application.scope.factory',
    'csui/utils/contexts/perspective/perspective.context.plugin',
    'csui/controls/globalmessage/globalmessage',
    'csui/utils/contexts/factories/connector'
], function ($, _, ApplicationScopeModelFactory, PerspectiveContextPlugin, GlobalMessage, ConnectionFactory) {
    'use strict';

    var KpodocextensionPerspectiveContextPlugin = PerspectiveContextPlugin.extend({

        constructor: function KpodocextensionPerspectiveContextPlugin(options) {
            PerspectiveContextPlugin.prototype.constructor.apply(this, arguments);

            this.applicationScope = this.context.getModel(ApplicationScopeModelFactory);
            this.options = {};
            this.options.connector = this.context.getObject(ConnectionFactory);
            this.listenTo(this.applicationScope, 'change:id', this._fetchKpodocextensionPerspective);
        },

        _fetchKpodocextensionPerspective: function(obj, id) {
            if (this.loadingPerspective) { return; }

            if (id === 'ddm') {
                this.applicationScope.set('breadcrumbsVisible', false);

                var kpodocextensionPerspective = 'json!kpodocextension/perspective/kpodocextension/kpodocextension.perspective.json';
                this.context.loadPerspective(kpodocextensionPerspective);
            }
        }
    });

    return KpodocextensionPerspectiveContextPlugin;
});
