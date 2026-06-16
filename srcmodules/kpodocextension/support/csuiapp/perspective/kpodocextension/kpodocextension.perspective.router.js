/* Smart UI: отдельные скрипты модуля грузятся вне глобального define — только csui.define */
csui.define(['csui/lib/underscore', 'csui/lib/backbone', 'csui/pages/start/perspective.router','csui/utils/contexts/factories/application.scope.factory'],
    function (_, Backbone, PerspectiveRouter, ApplicationScopeModelFactory) {
    'use strict';

    var KpodocextensionPerspectiveRouter = PerspectiveRouter.extend({

        routes: {
            'ddm': 'openDdmPerspective',
            'ddm/*splat': 'openDdmPerspective'
        },

        constructor: function KpodocextensionPerspectiveRouter(options) {
            PerspectiveRouter.prototype.constructor.apply(this, arguments);

            this.applicationScope = this.context.getModel(ApplicationScopeModelFactory);
            this.listenTo(this.applicationScope, 'change:ddmPath', this._updateUrl);
        },

        // Без параметров (ddm) — список всех DDM; с параметрами (ddm/*splat) — конкретный DDM (матрица).
        openDdmPerspective: function(splat) {
            var ddmPath = splat || '';
            this.applicationScope.set({
                'id': 'ddm',
                'ddmPath': ddmPath
            });
        },

        onOtherRoute: function () {

        },
        
        _updateUrl: function () {
            var id = this.applicationScope.get('id');
            var ddmPath = this.applicationScope.get('ddmPath') || '';

            if (id === 'ddm') {
                var url = 'ddm';
                if (ddmPath) {
                    url += '/' + ddmPath;
                }
                this.navigate(url);
            }
        }

    });

    return KpodocextensionPerspectiveRouter;
});
