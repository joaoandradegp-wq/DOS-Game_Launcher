unit About;

interface

uses
  SysUtils, Forms, ExtCtrls, StdCtrls, Buttons, Vcl.Imaging.pngimage,
  Vcl.Controls, System.Classes;

{PHOBOS MODE - 01/05}
const
  SENHA_PHOBOS = '1234';   //<<< TROQUE A SENHA AQUI

type
  TForm7_About = class(TForm)
    Panel_Lateral: TPanel;
    IMG_LOGO: TImage;
    Linha: TBevel;
    MemoSIGIL: TMemo;
    SpeedButton1: TSpeedButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure MemoSIGILEnter(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
  private
    { Private declarations }
    {PHOBOS MODE - 02/05}
    FCliques:Integer;
    procedure LogoMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
  public
    { Public declarations }
  end;

var
  Form7_About: TForm7_About;

implementation

{PHOBOS MODE - 03/05}
uses Windows, Dialogs, Language, Unit1;

{$R *.dfm}

procedure TForm7_About.FormClose(Sender: TObject; var Action: TCloseAction);
begin
Form7_About.Release;
Form7_About:=Nil;
end;

procedure TForm7_About.FormActivate(Sender: TObject);
begin
Form7_About.Caption:=UpperCase(Lang_DGL(20)+' '+Application.Title);
MemoSIGIL.Text:=Lang_DGL(24);
{PHOBOS MODE - 04/05}
IMG_LOGO.OnMouseDown:=LogoMouseDown;
end;

procedure TForm7_About.FormKeyPress(Sender: TObject; var Key: Char);
begin
//-----------------
if (key = #27) then
Close;
//-----------------
end;

procedure TForm7_About.MemoSIGILEnter(Sender: TObject);
begin
ActiveControl:=Nil;
end;

{PHOBOS MODE - 05/05}
//OnMouseDown conta todos os cliques, mesmo os rapidos (o OnClick perde no duplo clique)
procedure TForm7_About.LogoMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
Senha:array of string;
begin
  if (Button <> mbLeft) or Phobos_Ativo then
  Exit;

Inc(FCliques);

  if FCliques < 10 then
  Exit;

FCliques:=0;
SetLength(Senha,1);
Senha[0]:='';

  //o #31 na frente do texto faz o campo mostrar a senha escondida
  if not InputQuery('PHOBOS MODE',[#31+Lang_DGL(59)],Senha) then
  Exit;

  if Senha[0] = SENHA_PHOBOS then
  begin
  Phobos_Ativo:=True;
  Close;
  end
  else
  MessageBox(Handle,PChar(Lang_DGL(60)),PChar(Application.Title),MB_ICONERROR+MB_OK);
end;

procedure TForm7_About.SpeedButton1Click(Sender: TObject);
begin
Close;
end;

end.
