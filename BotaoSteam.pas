unit BotaoSteam;

{ Botão verde estilo Steam (gradiente + ícone de play), extraído do ML Launcher.
  Sem dependências do resto do projeto. }

interface

uses
  System.SysUtils, System.Classes, System.Math,
  Winapi.Windows, Winapi.Messages,
  Vcl.Graphics, Vcl.Controls;

type
  TEstiloBotao = (esJogar, esInstalar, esAtualizar);

  {BOTÃO STEAM - 01/04}
  TBotaoSteam = class(TCustomControl)
  private
    FHover: Boolean;
    FDown: Boolean;
    FEstilo: TEstiloBotao;
    FProgresso: Integer; // -1 = sem barra; 0..100 = instalando
    procedure SetEstilo(const Value: TEstiloBotao);
    procedure SetProgresso(const Value: Integer);
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    property Caption;
    property Estilo: TEstiloBotao read FEstilo write SetEstilo;
    property Progresso: Integer read FProgresso write SetProgresso;
    property OnClick;
  end;

implementation

const
  // fonte carregada de um arquivo junto do programa; sem o arquivo, usa Segoe UI
  FONTE_ARQUIVO = 'CONFIG\font\Inter-Bold.ttf';
  FONTE_NOME    = 'Inter';       // nome da familia, como aparece ao abrir o .ttf

var
  FonteCarregada: Boolean = False;
  CaminhoFonte: string;

{BOTÃO STEAM - 02/04}
constructor TBotaoSteam.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Cursor := crHandPoint;
  Width := 240;
  Height := 40;
  if FonteCarregada then
  begin
    Font.Name := FONTE_NOME;
    Font.Style := [fsBold];
  end
  else
    Font.Name := 'Segoe UI';
  FProgresso := -1;
end;

procedure TBotaoSteam.SetEstilo(const Value: TEstiloBotao);
begin
  if FEstilo = Value then Exit;
  FEstilo := Value;
  Invalidate;
end;

procedure TBotaoSteam.SetProgresso(const Value: Integer);
begin
  if FProgresso = Value then Exit;
  FProgresso := Value;
  Invalidate;
end;

procedure TBotaoSteam.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  FHover := True;
  Invalidate;
end;

procedure TBotaoSteam.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHover := False;
  FDown := False;
  Invalidate;
end;

procedure TBotaoSteam.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TBotaoSteam.CMTextChanged(var Message: TMessage);
begin
  inherited;
  Invalidate;
end;

procedure TBotaoSteam.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
  if Button = mbLeft then
  begin
    FDown := True;
    Invalidate;
  end;
end;

procedure TBotaoSteam.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
  FDown := False;
  Invalidate;
end;

{BOTÃO STEAM - 03/04}
procedure TBotaoSteam.Paint;
const
  S = 4; // desenha 4x maior e reduz, para suavizar texto e icones
var
  Bmp: TBitmap;
  Esq, Dir, CorTexto: TColor;
  X, W, H, IconH, IconW, Gap, TextW, TextH, L, T: Integer;

  function Mistura(A, B: TColor; Pos, Total: Integer): TColor;
  begin
    Result := TColor(RGB(
      GetRValue(A) + (GetRValue(B) - GetRValue(A)) * Pos div Total,
      GetGValue(A) + (GetGValue(B) - GetGValue(A)) * Pos div Total,
      GetBValue(A) + (GetBValue(B) - GetBValue(A)) * Pos div Total));
  end;

begin
  W := Width * S;
  H := Height * S;

  Bmp := TBitmap.Create;
  try
  Bmp.PixelFormat := pf24bit;
  Bmp.SetSize(W, H);

  if FProgresso >= 0 then
  begin
    Bmp.Canvas.Brush.Style := bsSolid;
    Bmp.Canvas.Brush.Color := TColor(RGB(40, 58, 84));
    Bmp.Canvas.FillRect(Rect(0, 0, W, H));
    Bmp.Canvas.Brush.Color := TColor(RGB(26, 134, 230));
    Bmp.Canvas.FillRect(Rect(0, 0, MulDiv(W, FProgresso, 100), H));
    Bmp.Canvas.Font.Assign(Font);
    Bmp.Canvas.Font.Quality := fqAntialiased;
    Bmp.Canvas.Font.Color := clWhite;
    Bmp.Canvas.Font.Height := -Round(H * 0.36);
    while (Bmp.Canvas.Font.Height < -9 * S) and (Bmp.Canvas.TextWidth(Caption) > W - 12 * S) do
      Bmp.Canvas.Font.Height := Bmp.Canvas.Font.Height + 1;
    Bmp.Canvas.Brush.Style := bsClear;
    Bmp.Canvas.TextOut((W - Bmp.Canvas.TextWidth(Caption)) div 2,
                   (H - Bmp.Canvas.TextHeight(Caption)) div 2, Caption);
    Exit;
  end;

  // cores do gradiente (esquerda -> direita), como o botão JOGAR da Steam
  if not Enabled then
  begin
    Esq := TColor(RGB(82, 90, 100));
    Dir := TColor(RGB(66, 72, 80));
    CorTexto := TColor(RGB(150, 158, 168));
  end
  else
  begin
    CorTexto := clWhite;
    if FEstilo <> esJogar then // azul: instalar / atualizar
    begin
      if FDown then
      begin
        Esq := TColor(RGB(0, 138, 214));
        Dir := TColor(RGB(24, 86, 186));
      end
      else if FHover then
      begin
        Esq := TColor(RGB(36, 196, 255));
        Dir := TColor(RGB(48, 134, 244));
      end
      else
      begin
        Esq := TColor(RGB(6, 170, 245));
        Dir := TColor(RGB(34, 110, 220));
      end;
    end
    else if FDown then
    begin
      Esq := TColor(RGB(52, 160, 38));
      Dir := TColor(RGB(16, 140, 70));
    end
    else if FHover then
    begin
      Esq := TColor(RGB(104, 224, 60));
      Dir := TColor(RGB(36, 200, 108));
    end
    else
    begin
      Esq := TColor(RGB(84, 204, 48));
      Dir := TColor(RGB(24, 178, 90));
    end;
  end;

  for X := 0 to W - 1 do
  begin
    Bmp.Canvas.Brush.Color := Mistura(Esq, Dir, X, Max(W - 1, 1));
    Bmp.Canvas.FillRect(Rect(X, 0, X + 1, H));
  end;

  IconH := Round(H * 0.34);
  IconW := Round(IconH * 0.9);
  Gap := Round(H * 0.3);

  // diminui a fonte até o ícone + texto caberem no botão
  // altura da fonte em pixels proporcional à altura do botão (que já vem escalada pelo DPI)
  Bmp.Canvas.Font.Assign(Font);
  Bmp.Canvas.Font.Quality := fqAntialiased;
  Bmp.Canvas.Font.Color := CorTexto;
  Bmp.Canvas.Font.Height := -Round(H * 0.38);
  while (Bmp.Canvas.Font.Height < -9 * S) and
        (IconW + Gap + Bmp.Canvas.TextWidth(Caption) > W - 16 * S) do
    Bmp.Canvas.Font.Height := Bmp.Canvas.Font.Height + 1;
  TextW := Bmp.Canvas.TextWidth(Caption);
  TextH := Bmp.Canvas.TextHeight(Caption);

  L := (W - (IconW + Gap + TextW)) div 2;
  T := (H - IconH) div 2;

  Bmp.Canvas.Brush.Style := bsSolid;
  Bmp.Canvas.Brush.Color := CorTexto;
  Bmp.Canvas.Pen.Color := CorTexto;
  if (FEstilo = esJogar) or (not Enabled) then
    Bmp.Canvas.Polygon([Point(L, T), Point(L, T + IconH), Point(L + IconW, T + IconH div 2)])
  else
  begin
    // icone de download: haste, ponta da seta e base
    Bmp.Canvas.FillRect(Rect(L + IconW * 3 div 8, T, L + IconW * 5 div 8, T + IconH div 2));
    Bmp.Canvas.Polygon([Point(L, T + IconH * 3 div 8), Point(L + IconW, T + IconH * 3 div 8),
                    Point(L + IconW div 2, T + IconH * 3 div 4)]);
    Bmp.Canvas.FillRect(Rect(L, T + IconH - Max(2 * S, IconH div 7), L + IconW, T + IconH));
  end;

  Bmp.Canvas.Brush.Style := bsClear;
  Bmp.Canvas.TextOut(L + IconW + Gap, (H - TextH) div 2, Caption);
  finally
    // tambem roda quando a barra de progresso sai com Exit
    SetStretchBltMode(Canvas.Handle, HALFTONE);
    SetBrushOrgEx(Canvas.Handle, 0, 0, nil);
    StretchBlt(Canvas.Handle, 0, 0, Width, Height,
      Bmp.Canvas.Handle, 0, 0, Bmp.Width, Bmp.Height, SRCCOPY);
    Bmp.Free;
  end;
end;

{BOTÃO STEAM - 04/04}
initialization
  CaminhoFonte := ExtractFilePath(ParamStr(0)) + FONTE_ARQUIVO;
  if FileExists(CaminhoFonte) then
    FonteCarregada := AddFontResourceEx(PChar(CaminhoFonte), FR_PRIVATE, nil) > 0;

finalization
  if FonteCarregada then
    RemoveFontResourceEx(PChar(CaminhoFonte), FR_PRIVATE, nil);

end.
