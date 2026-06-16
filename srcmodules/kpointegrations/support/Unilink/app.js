var UniApp = ( function() {
	
	// constructor
	UniApp = function () {
		function BackToHref(){
			var theURL;
			theURL = gv.nextUrl;	
			location.href = theURL;
		};
		
		function copyToClipboard(text) {
			if (window.clipboardData && window.clipboardData.setData) {
				// IE specific code path to prevent textarea being shown while dialog is visible.
				return clipboardData.setData("Text", text);
			} else if (document.queryCommandSupported && document.queryCommandSupported("copy")) {
				var textarea = document.createElement("textarea");
				textarea.textContent = text;
				textarea.style.position = "fixed";  // Prevent scrolling to bottom of page in MS Edge.
				document.body.appendChild(textarea);
				textarea.select();
				try {
					return document.execCommand("copy");  // Security exception may be thrown by some browsers.
				} catch (ex) {
					console.warn("Copy to clipboard failed.", ex);
					return false;
				} finally {
					document.body.removeChild(textarea);
				}
			}
		}
		
		function CopyUnilinkRef(){
			var Unilink = $("#UnilinkSelectRef").val();
			if (Unilink != undefined/* && window.clipboardData*/) {
				copyToClipboard(Unilink)
			} else {
				alert('Fail to copy');
			}
		};
		
		function ChangePublish( version, major, minor, isminormajor ) {
			Promise.resolve( $.ajax( {
				type: "POST",  
				url: gv.urlPref,
				data: {
					"func": "pmeuni.ChangePublish",
					"nodeid": gv.nodeid,
					"versionid": version,
					"major": major,
					"minor": minor,
					"isminormajor": isminormajor
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					window.location.reload();
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				alert( gv.error_1 + ":" + err.message );
			} )
		};
		$('#CopyUnilinkRef').on('click', function () {
			CopyUnilinkRef();
		});
		$('#BackToHref').on('click', function () {
			BackToHref();
		});
		$('#SaveUnilinkRef').on('click', function ( ev ) {
			var version = $('#Publish').val(),
				major = $('#Publish').children('option:selected').data('major'),
				minor = $('#Publish').children('option:selected').data('minor'),
				isminormajor = $('#Publish').children('option:selected').data('isminormajor');
			ChangePublish( version, major, minor, isminormajor );
		});
		$('#SaveUnilinkRef1').on('click', function ( ev ) {
			var version = $('#SelectVersion').val(),
				major = $('#SelectVersion').children('option:selected').data('major'),
				minor = $('#SelectVersion').children('option:selected').data('minor'),
				isminormajor = $('#SelectVersion').children('option:selected').data('isminormajor');
			ChangePublish( version, major, minor, isminormajor );
		});
		$('#Publish').on('change', function ( ev ) {
			$('#UnilinkRef').val('http://unilink.kio.kz/open/' + gv.nodeid + '/' + $('#Publish').val() + '/publish');
		});
		$('#SelectVersion').on('change', function ( ev ) {
			var v = $('#SelectVersion').val(),
				major = $('#SelectVersion').children('option:selected').data('major'),
				minor = $('#SelectVersion').children('option:selected').data('minor'),
				islast = $('#SelectVersion').children('option:selected').data('last'),
				isminormajor = $('#SelectVersion').children('option:selected').data('isminormajor');
			if( gv.lastVersion == v ) {
				if( islast === 1 ) {
					$('#UnilinkSelectRef').val('http://unilink.kio.kz/open/' + gv.nodeid);
				} else if( islast === 0 ) {
					if( isminormajor ) {
						$('#UnilinkSelectRef').val('http://unilink.kio.kz/open/' + gv.nodeid + '/' + major + '_' + minor + '');
					} else {
						$('#UnilinkSelectRef').val('http://unilink.kio.kz/open/' + gv.nodeid + '/' + v + '');
					}
				} else if( islast === 2 ) {
					$('#UnilinkSelectRef').val('http://unilink.kio.kz/open/' + gv.nodeid + '/pub');
				}
			} else {
				if( islast !== 2 ) {
					if( isminormajor ) {
						$('#UnilinkSelectRef').val('http://unilink.kio.kz/open/' + gv.nodeid + '/' + major + '_' + minor + '');
					} else {
						$('#UnilinkSelectRef').val('http://unilink.kio.kz/open/' + gv.nodeid + '/' + v + '');
					}
				} else {
					$('#UnilinkSelectRef').val('http://unilink.kio.kz/open/' + gv.nodeid + '/pub');
				}
			}
		});
	};
	return UniApp;
} )();