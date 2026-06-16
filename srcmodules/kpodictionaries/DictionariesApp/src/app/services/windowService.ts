import { Injectable, Inject } from '@angular/core';
import { Component, NgZone } from '@angular/core';
import { DOCUMENT } from '@angular/common';
declare var $: any;

@Injectable({
  providedIn: 'root',
})
export class WindowService {
  leftPanelWidth = 300;
  windowHeightOfset = 100;
  leftPanelOldWidth = 0;
  constructor(@Inject(DOCUMENT) private document: Document, private ngZone: NgZone) {
    window.onresize = (e) => {
        ngZone.run(() => {
            //console.log(window.innerWidth);
            //console.log(window.innerHeight);
        });
    };
  }
  get nativeWindow(): Window {
    
    return this.document.defaultView as Window;
  }
  baseModalWindowTableContentStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'height': h-20-128-64 +'px',
      'width': w-20 +'px',
      'overflow':'hidden',
      'overflow-y':'auto'
    }
  }

  baseModalWindowContentStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'height': h-20-128 +'px',
      'width': w-20 +'px'
    }
  }
  
  baseModalWindowContentStyleWithoutSearch(): object {

    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'height': h-20-128-60 +'px',
      'width': w-20 +'px'
    }
  }

  baseModalWindowStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'height': h-20 +'px',
      'width': w-20 +'px'
    }
  }

  maincContentStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'height': h-30 +'px'
    }
  }

  leftPanelStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'flex': '0 0 auto',
      'width': (w/2 - w/10) +'px',
      "max-width":(w - 28) +'px'
    };
  }

  rightPanelStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
      
    return {
      'flex': '0 0 auto',
      'width': w - $("#panel-left").width() - 28 +'px',
      "max-width":(w - 28) +'px'
    };
  }

  leftPanelContentStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'flex': '0 0 auto',
      'height': h-94 +'px',
      'width': '100%',
      "max-width":(w - 28) +'px',
      'overflow':'hidden',
      'overflow-y':'auto'
    };
  }

  leftPanelContentTableStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'height': h-154 +'px',
      'overflow':'hidden',
      'overflow-y':'auto'
    };
  }

  rightPanelContentTableStyle(): object {
    let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
        w:number = this.nativeWindow.innerWidth;
    return {
      'height': h-94 +'px',
      'width': '100%',
      'overflow':'auto'
    };
  }

  resizeLeft(): void {
			let h:number = this.nativeWindow.innerHeight,
      w:number = this.nativeWindow.innerWidth;

			var lp = $("#panel-left");
			if( lp.width() > w - 30 ) {
				lp.css( "width", this.leftPanelOldWidth + "px" );
				let lopObj = {'dictionaryLeftPanelWidth':this.leftPanelOldWidth};
        navigator.clipboard.writeText(JSON.stringify(lopObj));
				return
			}
			if( lp.width() <  w - 30 &&
				lp.width() > 10 
				) {
				this.leftPanelOldWidth = lp.width();
				let lopObj = {'dictionaryLeftPanelWidth':0};
        navigator.clipboard.writeText(JSON.stringify(lopObj));
				lp.css( "width", "0px" );
				return
			}
			lp.css( "width", this.leftPanelOldWidth + "px" );
			let lopObj = {'dictionaryLeftPanelWidth':this.leftPanelOldWidth};
      navigator.clipboard.writeText(JSON.stringify(lopObj));
	}

	resizeRight(): void {
      let h:number = this.nativeWindow.innerHeight - this.windowHeightOfset,
      w:number = this.nativeWindow.innerWidth;
			var lp = $("#panel-left");
			if( lp.width() <= 30 ) {
				lp.css( "width", this.leftPanelOldWidth + "px" );
				let lopObj = {'dictionaryLeftPanelWidth':this.leftPanelOldWidth};
        navigator.clipboard.writeText(JSON.stringify(lopObj));
				return
			}
			if( lp.width() <= w - 30 ) {
				this.leftPanelOldWidth = lp.width();
				lp.css( "width", w + "px" );
				let lopObj = {'dictionaryLeftPanelWidth':this.leftPanelOldWidth};
        navigator.clipboard.writeText(JSON.stringify(w));
				return
			}
			lp.css( "width", this.leftPanelOldWidth + "px" );
			let lopObj = {'dictionaryLeftPanelWidth':this.leftPanelOldWidth};
        navigator.clipboard.writeText(JSON.stringify(lopObj));
	}
}