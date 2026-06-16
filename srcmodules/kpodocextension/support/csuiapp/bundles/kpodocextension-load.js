csui.require.config({
  bundles: {
'kpodocextension/bundles/kpodocextension-all': [
    'kpodocextension/perspective/kpodocextension/kpodocextension.perspective.router',
    'kpodocextension/perspective/kpodocextension/kpodocextension.perspective.context.plugin',
    'json!kpodocextension/perspective/kpodocextension/kpodocextension.perspective.json',
    'kpodocextension/widgets/ddm/ddm.view',
    'json!kpodocextension/kpodocextension-extensions.json'
]
  }
});
/* Smart UI: отдельные скрипты модуля грузятся вне глобального define — только csui.define */
csui.define('kpodocextension/perspective/kpodocextension/kpodocextension.perspective.router',['csui/lib/underscore', 'csui/lib/backbone', 'csui/pages/start/perspective.router','csui/utils/contexts/factories/application.scope.factory'],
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

csui.define('kpodocextension/perspective/kpodocextension/kpodocextension.perspective.context.plugin',['csui/lib/jquery',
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


csui.define('json!kpodocextension/perspective/kpodocextension/kpodocextension.perspective.json',{
    "type": "left-center-right",
    "options": {
        "center": {
            "type": "kpodocextension/widgets/ddm"
        }
    }
}
);

csui.define('kpodocextension/widgets/ddm/ddm.view',[
    'csui/lib/jquery',
    'csui/lib/marionette',
    'csui/utils/contexts/factories/application.scope.factory',
    'csui/utils/contexts/factories/connector',
    'csui/utils/contexts/factories/user',
    'csui/controls/progressblocker/blocker',
    'i18n!kpodocextension/widgets/ddm/impl/nls/lang',
    'hbs!kpodocextension/widgets/ddm/impl/ddm'
], function ($, Marionette, ApplicationScopeModelFactory, ConnectorFactory, UserModelFactory, BlockingView, lang, template) {
    'use strict';

    // Для отладки: в DOM ищите data-kpodocextension-stage (shadow-ready → before-mount → after-mount) и data-kpodocextension-mount (react-root, entry), в mount.tsx — data-kpodocextension-mount-stage (createRoot → rendered).
    var REACT_APP_GLOBAL_KEY = 'kpodocextension/bundles/react-app';
    var CONTAINER_SELECTOR = '#react-app-container';
    var REACT_APP_ROOT_ID = 'react-app-root';
    var CHAKRA_VARS_ROOT_ID = 'chakra-css-vars-root';
    var CSS_ID = 'kpodocextension-react-app-css';

    function getBaseUrl(connector) {
        return (connector.connection.supportPath || '/img') + '/kpodocextension/csuiapp/bundles/react-bundles/react-app';
    }

    function getCacheBust(connector) {
        var conn = connector && connector.connection;
        if (conn && (conn.applicationVersion || conn.version)) {
            return '?v=' + (conn.applicationVersion || conn.version);
        }
        var script = document.querySelector('script[src*="kpodocextension"][src*=".js"]');
        if (script && script.src) {
            var m = script.src.match(/[?&]v=([^&]+)/);
            if (m) {
                return '?v=' + m[1];
            }
        }
        return '';
    }

    function ensureCss(url, parentNode) {
        var root = parentNode || document;
        var link = root.getElementById ? root.getElementById(CSS_ID) : null;
        if (link) {
            link.href = url;
            return;
        }
        link = document.createElement('link');
        link.id = CSS_ID;
        link.rel = 'stylesheet';
        link.href = url;
        (parentNode || document.head).appendChild(link);
    }

    // basePath из перспективы: пустой — список DDM, непустой (project/contractor/contract) — конкретный DDM.
    function buildParamsFromContext(view) {
        var scope = view.context.getModel(ApplicationScopeModelFactory);
        var user = view.context.getModel(UserModelFactory);
        return {
            basePath: (scope && scope.get && scope.get('ddmPath')) || '',
            token: view.connector.connection.session && view.connector.connection.session.ticket,
            baseUrl: view.connector.connection.url || '',
            initialUser: (user && user.get && user.get('id')) ? (user.toJSON ? user.toJSON() : user.attributes) : null,
            locales: lang || {}
        };
    }

    var DDMView = Marionette.LayoutView.extend({
        template: template,
        className: 'kpodocextension-ddm-widget',

        constructor: function DDMView(options) {
            this.context = options.context;
            this.connector = this.context.getObject(ConnectorFactory);
            Marionette.LayoutView.prototype.constructor.apply(this, arguments);
            BlockingView.imbue(this);
        },

        onRender: function () {
            this.blockActions();
            // Чтобы height: 100% по цепочке до React-корня работал и появился скролл
            this.$el.css({ height: '100%', minHeight: 0, display: 'flex', flexDirection: 'column' });
        },

        // После рендера: .kpodocextension-ddm-widget > #react-app-container (пустой) + .load-container (BlockingView).
        // После doMount: host #react-app-container получает shadow-root, внутри — CSS и div для React; лоадер скрывается при unblockActions().
        onDomRefresh: function () {
            var host = this.$(CONTAINER_SELECTOR)[0];
            if (!host || !document.body.contains(host)) {
                this.unblockActions();
                return;
            }

            var baseUrl = getBaseUrl(this.connector);
            var cacheBust = getCacheBust(this.connector);
            var cssUrl = baseUrl + '.css' + cacheBust;

            var self = this;
            var doMount = function () {
                console.log('[DDM view] doMount start');
                var el = self.$(CONTAINER_SELECTOR)[0];
                if (!el || !document.body.contains(el)) {
                    console.warn('[DDM view] host not found or not in body', { hasEl: !!el });
                    self.unblockActions();
                    return;
                }
                el.setAttribute('data-kpodocextension-stage', 'shadow-ready');
                // host = #react-app-container из шаблона (пустой div)
                if (!el.shadowRoot) {
                    el.attachShadow({ mode: 'open' });
                }
                var shadowRoot = el.shadowRoot;
                // Чтобы MiniCssExtractPlugin при подгрузке чанков (discipline-settings.css и т.д.) вставлял <link> в shadow, а не в document.head
                if (typeof window !== 'undefined') {
                    window.__kpodocextension_shadowRoot = shadowRoot;
                }
                // CSS только внутри shadow — изоляция стилей от CSUI
                ensureCss(cssUrl, shadowRoot);
                var inner = shadowRoot.getElementById(REACT_APP_ROOT_ID) || shadowRoot.getElementById(CHAKRA_VARS_ROOT_ID);
                if (!inner) {
                    inner = document.createElement('div');
                    inner.id = REACT_APP_ROOT_ID;
                    inner.className = 'react-app-container';
                    inner.style.cssText = 'width:100%;height:100%;min-height:0;flex:1 1 0%;overflow:auto;box-sizing:border-box;display:flex;flex-direction:column;';
                    shadowRoot.appendChild(inner);
                }
                inner.setAttribute('data-kpodocextension-mount', 'react-root');
                inner.setAttribute('data-kpodocextension-stage', 'before-mount');

                var ReactApp = window[REACT_APP_GLOBAL_KEY];
                if (!ReactApp) {
                    console.warn('[DDM view] ReactApp not in window:', REACT_APP_GLOBAL_KEY);
                    self.unblockActions();
                    return;
                }
                var params = buildParamsFromContext(self);
                var module = ReactApp.default || ReactApp;
                if (!module || !module.mount) {
                    console.warn('[DDM view] module.mount missing', { hasDefault: !!ReactApp.default, hasMount: !!(module && module.mount) });
                    self.unblockActions();
                    return;
                }
                console.log('[DDM view] calling module.mount(inner, params)');
                self.reactAppInstance = module;
                module.mount(inner, params);
                inner.setAttribute('data-kpodocextension-stage', 'after-mount');
                console.log('[DDM view] doMount done');
                self.unblockActions();
            };

            var script = document.querySelector('script[src*="react-app.js"]');
            if (script && script.getAttribute('data-loaded')) {
                doMount();
                return;
            }
            if (script) {
                script.addEventListener('load', doMount);
                return;
            }

            var scriptEl = document.createElement('script');
            scriptEl.src = baseUrl + '.js' + cacheBust;
            scriptEl.async = true;
            scriptEl.onload = function () {
                scriptEl.setAttribute('data-loaded', '1');
                doMount();
            };
            scriptEl.onerror = function () {
                self.unblockActions();
            };
            document.head.appendChild(scriptEl);
        },

        onDestroy: function () {
            if (this.reactAppInstance && this.reactAppInstance.unmount) {
                this.reactAppInstance.unmount();
                this.reactAppInstance = null;
            }
            if (typeof window !== 'undefined' && window.__kpodocextension_shadowRoot) {
                window.__kpodocextension_shadowRoot = null;
            }
        }
    });

    return DDMView;
});


csui.define('json!kpodocextension/kpodocextension-extensions.json',{
  "csui/models/server.module/server.module.collection": {
    "modules": {
      "kpodocextension": {
        "version": "1.0"
      }
    }
  },
  "csui/pages/start/perspective.routing": {
    "extensions": {
      "kpodocextension": [
        "kpodocextension/perspective/kpodocextension/kpodocextension.perspective.router"
      ]
    }
  },
  "csui/utils/contexts/perspective/perspective.context": {
    "extensions": {
      "kpodocextension": [
        "kpodocextension/perspective/kpodocextension/kpodocextension.perspective.context.plugin"
      ]
    }
  },
  "csui/models/widget/widget.collection": {
    "widgets": {
      "kpodocextension": [
        "kpodocextension/widgets/ddm"
      ]
    }
  }
}
);

csui.define('bundles/kpodocextension-all',[
    'kpodocextension/perspective/kpodocextension/kpodocextension.perspective.router',
    'kpodocextension/perspective/kpodocextension/kpodocextension.perspective.context.plugin',
    'json!kpodocextension/perspective/kpodocextension/kpodocextension.perspective.json',
    'kpodocextension/widgets/ddm/ddm.view',
    'json!kpodocextension/kpodocextension-extensions.json'
], {});
csui.require(['require', 'css'], function (require, css) {
    css.styleLoad(require, 'kpodocextension/bundles/kpodocextension-all', true);
});

