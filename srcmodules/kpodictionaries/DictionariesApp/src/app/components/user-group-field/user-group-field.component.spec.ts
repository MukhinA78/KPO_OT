import { ComponentFixture, TestBed } from '@angular/core/testing';

import { UseGroupFieldComponent } from './user-group-field.component';

describe('UseGroupFieldComponent', () => {
  let component: UseGroupFieldComponent;
  let fixture: ComponentFixture<UseGroupFieldComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [UseGroupFieldComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(UseGroupFieldComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
