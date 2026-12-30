unit unit9;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs,
  ExtCtrls, Grids, StdCtrls;

type
  TForm1 = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Edit1: TEdit;
    Edit2: TEdit;
    Edit3: TEdit;
    Edit4: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    PaintBox1: TPaintBox;
    StringGrid1: TStringGrid;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    procedure DrawAll(Mode: Integer);
  public
  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

const
  LEFT = 1; RIGHT = 2; TOP = 4; BOTTOM = 8;

function Encode(x, y, xmin, ymin, xmax, ymax: Integer): Integer;
begin
  Result := 0;
  if x < xmin then Result := Result or LEFT;
  if x > xmax then Result := Result or RIGHT;
  if y < ymin then Result := Result or TOP;
  if y > ymax then Result := Result or BOTTOM;
end;

function CohenSutherland(x1, y1, x2, y2, xmin, ymin, xmax, ymax: Integer;
  var x1o, y1o, x2o, y2o: Integer): Boolean;
var
  code1, code2, codeOut, x, y: Integer;
begin
  x1o := x1; y1o := y1; x2o := x2; y2o := y2;
  while True do
  begin
    code1 := Encode(x1o, y1o, xmin, ymin, xmax, ymax);
    code2 := Encode(x2o, y2o, xmin, ymin, xmax, ymax);
    if (code1 or code2) = 0 then begin Result := True; Exit; end;
    if (code1 and code2) <> 0 then begin Result := False; Exit; end;
    if code1 <> 0 then codeOut := code1 else codeOut := code2;

    if (codeOut and TOP) <> 0 then
    begin
      if y2o = y1o then begin Result := False; Exit; end;
      x := x1o + (x2o - x1o) * (ymin - y1o) div (y2o - y1o);
      y := ymin;
    end
    else if (codeOut and BOTTOM) <> 0 then
    begin
      if y2o = y1o then begin Result := False; Exit; end;
      x := x1o + (x2o - x1o) * (ymax - y1o) div (y2o - y1o);
      y := ymax;
    end
    else if (codeOut and RIGHT) <> 0 then
    begin
      if x2o = x1o then begin Result := False; Exit; end;
      y := y1o + (y2o - y1o) * (xmax - x1o) div (x2o - x1o);
      x := xmax;
    end
    else if (codeOut and LEFT) <> 0 then
    begin
      if x2o = x1o then begin Result := False; Exit; end;
      y := y1o + (y2o - y1o) * (xmin - x1o) div (x2o - x1o);
      x := xmin;
    end;

    if codeOut = code1 then begin x1o := x; y1o := y; end
    else begin x2o := x; y2o := y; end;
  end;
end;

procedure MidpointClip(x1, y1, x2, y2, xmin, ymin, xmax, ymax, depth: Integer;
  Canvas: TCanvas);
var
  code1, code2, xm, ym: Integer;
begin
  code1 := Encode(x1, y1, xmin, ymin, xmax, ymax);
  code2 := Encode(x2, y2, xmin, ymin, xmax, ymax);
  if (code1 or code2) = 0 then
  begin
    Canvas.MoveTo(x1, y1);
    Canvas.LineTo(x2, y2);
    Exit;
  end;
  if (code1 and code2) <> 0 then Exit;
  if depth <= 0 then Exit;
  xm := (x1 + x2) div 2;
  ym := (y1 + y2) div 2;
  MidpointClip(x1, y1, xm, ym, xmin, ymin, xmax, ymax, depth - 1, Canvas);
  MidpointClip(xm, ym, x2, y2, xmin, ymin, xmax, ymax, depth - 1, Canvas);
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  i: Integer;
const
  Rows: array[0..7, 0..3] of Integer = (
    ( 50,  50, 350, 350),
    ( 50, 150, 150, 250),
    (250, 150, 350, 250),
    (150,  50, 250, 150),
    (150, 250, 250, 350),
    (150, 150, 250, 250),
    (400, 100, 500, 200),
    (200, 400, 300, 500)
  );
begin
  StringGrid1.ColCount := 4;
  StringGrid1.RowCount := 9;
  StringGrid1.FixedRows := 1;
  StringGrid1.Cells[0,0] := 'X1';
  StringGrid1.Cells[1,0] := 'Y1';
  StringGrid1.Cells[2,0] := 'X2';
  StringGrid1.Cells[3,0] := 'Y2';
  for i := 0 to 7 do
  begin
    StringGrid1.Cells[0, i+1] := IntToStr(Rows[i, 0]);
    StringGrid1.Cells[1, i+1] := IntToStr(Rows[i, 1]);
    StringGrid1.Cells[2, i+1] := IntToStr(Rows[i, 2]);
    StringGrid1.Cells[3, i+1] := IntToStr(Rows[i, 3]);
  end;
  Edit1.Text := '100';
  Edit2.Text := '100';
  Edit3.Text := '300';
  Edit4.Text := '300';
end;

procedure TForm1.DrawAll(Mode: Integer);
var
  xmin, ymin, xmax, ymax, i, x1, y1, x2, y2, x1o, y1o, x2o, y2o: Integer;
begin
  xmin := StrToIntDef(Edit1.Text, 100);
  ymin := StrToIntDef(Edit2.Text, 100);
  xmax := StrToIntDef(Edit3.Text, 300);
  ymax := StrToIntDef(Edit4.Text, 300);

  // Очистить белым
  PaintBox1.Canvas.Brush.Style := bsSolid;
  PaintBox1.Canvas.Brush.Color := clWhite;
  PaintBox1.Canvas.FillRect(PaintBox1.ClientRect);
  PaintBox1.Canvas.Brush.Style := bsClear;

  // Рамка окна (чёрная)
  PaintBox1.Canvas.Pen.Style := psSolid;
  PaintBox1.Canvas.Pen.Mode := pmCopy;
  PaintBox1.Canvas.Pen.Color := clBlack;
  PaintBox1.Canvas.Pen.Width := 2;
  PaintBox1.Canvas.Rectangle(xmin, ymin, xmax, ymax);
  PaintBox1.Canvas.Pen.Width := 1;

  // Отрезки
  for i := 1 to StringGrid1.RowCount - 1 do
  begin
    if (StringGrid1.Cells[0,i] = '') or (StringGrid1.Cells[1,i] = '') or
       (StringGrid1.Cells[2,i] = '') or (StringGrid1.Cells[3,i] = '') then
      Continue;

    x1 := StrToIntDef(StringGrid1.Cells[0,i], 0);
    y1 := StrToIntDef(StringGrid1.Cells[1,i], 0);
    x2 := StrToIntDef(StringGrid1.Cells[2,i], 0);
    y2 := StrToIntDef(StringGrid1.Cells[3,i], 0);

    // Цвет задаём явно ПЕРЕД каждой отрисовкой
    PaintBox1.Canvas.Pen.Style := psSolid;
    PaintBox1.Canvas.Pen.Mode := pmCopy;

    if Mode = 1 then
    begin
      PaintBox1.Canvas.Pen.Color := clBlue;
      PaintBox1.Canvas.MoveTo(x1, y1);
      PaintBox1.Canvas.LineTo(x2, y2);
    end
    else if Mode = 2 then
    begin
      PaintBox1.Canvas.Pen.Color := clRed;
      if CohenSutherland(x1, y1, x2, y2, xmin, ymin, xmax, ymax,
                          x1o, y1o, x2o, y2o) then
      begin
        PaintBox1.Canvas.MoveTo(x1o, y1o);
        PaintBox1.Canvas.LineTo(x2o, y2o);
      end;
    end
    else if Mode = 3 then
    begin
      PaintBox1.Canvas.Pen.Color := clGreen;
      MidpointClip(x1, y1, x2, y2, xmin, ymin, xmax, ymax,
                   18, PaintBox1.Canvas);
    end;
  end;
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
  DrawAll(1);
end;

procedure TForm1.Button2Click(Sender: TObject);
begin
  DrawAll(2);
end;

procedure TForm1.Button3Click(Sender: TObject);
begin
  DrawAll(3);
end;

procedure TForm1.Button4Click(Sender: TObject);
begin
  PaintBox1.Canvas.Brush.Style := bsSolid;
  PaintBox1.Canvas.Brush.Color := clWhite;
  PaintBox1.Canvas.FillRect(PaintBox1.ClientRect);
  PaintBox1.Canvas.Brush.Style := bsClear;
end;

end.
