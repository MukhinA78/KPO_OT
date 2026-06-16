import { ComponentFixture, TestBed } from '@angular/core/testing';

import { DictionaryRefFieldComponent } from './dictionary-ref-field.component';

describe('DictionaryRefFieldComponent', () => {
  let component: DictionaryRefFieldComponent;
  let fixture: ComponentFixture<DictionaryRefFieldComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [DictionaryRefFieldComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(DictionaryRefFieldComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
