import { NativeDateAdapter } from '@angular/material/core';
import { MAT_DATE_LOCALE } from '@angular/material/core';
import { Inject, Injectable } from '@angular/core';

@Injectable()
export class CustomDateAdapter extends NativeDateAdapter {
  constructor(@Inject(MAT_DATE_LOCALE) matDateLocale: string) {
    super(matDateLocale);
  }
  override format(date: Date, displayFormat: any): string {
    // Implement your custom formatting logic here
    // For example, to format as DD-MM-YYYY:
    const day = date.getDate();
    const month = date.getMonth() + 1; // Month is 0-indexed
    const year = date.getFullYear();

    return `${this._to2digit(day)}.${this._to2digit(month)}.${year}`;
  }

  private _to2digit(n: number): string {
    return ('00' + n).slice(-2);
  }
}