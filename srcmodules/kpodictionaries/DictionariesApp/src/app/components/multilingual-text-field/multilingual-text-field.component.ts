import { Component, Input, Output, EventEmitter } from '@angular/core';
import { NgStyle, CommonModule } from "@angular/common";
import { MatInputModule } from '@angular/material/input';
import { FormsModule } from '@angular/forms';
import { MatFormFieldModule } from "@angular/material/form-field";
import { MatIconModule } from '@angular/material/icon';
import { MatTooltipModule } from '@angular/material/tooltip';

declare var $: any;

@Component({
  selector: 'app-multilingual-text-field',
  imports: [
    MatFormFieldModule, 
    FormsModule,
    MatIconModule,
    MatInputModule, 
    NgStyle, 
    CommonModule, MatTooltipModule],
  templateUrl: './multilingual-text-field.component.html',
  styleUrl: './multilingual-text-field.component.css'
})
export class MultilingualTextField {

  @Input() locales: any = null;
  @Input() locale: string = "";
  @Input() required: boolean = false;
  @Input() model: any = null;
  @Input() key: string;
  @Input() label: string;

  localesDataIsShowed:boolean = false;
  localesDataDysplayedType:string ="none";

  ngAfterViewInit(): void {
    
  }

  colapse() {

    this.hideLocalesData();
  }

  clearValue() {

    this.model[this.locale][this.key] = "";
  }

  showLocalesData() {

    if (this.localesDataIsShowed) {
      this.hideLocalesData();
      return;
    }
    this.localesDataIsShowed = true;
    this.localesDataDysplayedType = "block";
  }

  hideLocalesData() {

    this.localesDataDysplayedType = "none";
    this.localesDataIsShowed = false;
  }

  showHideLocalesData() {

    return {
      height:"auto",
      overflow:"hide",
      "overflow-y":"hide",
      display:this.localesDataDysplayedType,
      "padding-left": "30px"
    }
  }
}