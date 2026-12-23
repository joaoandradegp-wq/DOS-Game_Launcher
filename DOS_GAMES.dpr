program dos_games;

{$R *.dres}

uses
  Forms,
  Windows,
  ShellAPI,
  SysUtils,
  Classes,
  Unit1 in 'Unit1.pas' {Form1_DGL},
  DLC in 'DLC.pas' {Form2_DLC},
  QUAKE_NameFun in 'QUAKE_NameFun.pas' {Form3_NameFun},
  MAP_Select in 'MAP_Select.pas' {Form4_Select},
  Splash in 'Splash.pas' {Form5_Splash},
  Mouse_Sense in 'Mouse_Sense.pas' {Form6_Mouse},
  About in 'About.pas' {Form7_About},
  HEXEN_Class in 'HEXEN_Class.pas' {Form8_HexenClass},
  Language in 'Language.pas',
  Funcoes in 'Funcoes.pas',
  NO_DOSBOX_Bind in 'NO_DOSBOX_Bind.pas',
  ZDOOM_Bind in 'ZDOOM_Bind.pas',
  DOSBOX_Bind_FPS in 'DOSBOX_Bind_FPS.pas',
  QUAKE_Bind in 'QUAKE_Bind.pas',
  UIUtils in 'UIUtils.pas',
  PastaMonitor in 'PastaMonitor.pas',
  Vcl.Themes,
  Vcl.Styles,
  BotaoSteam in 'BotaoSteam.pas',
  Atualizador in 'Atualizador.pas',
  Imagens in 'Imagens.pas',
  Instalador in 'Instalador.pas';

{$R *.res}

const
//----------------------------------------------------------
DGL_VERSAO_Global = '3.0';
DGL_VERSAO        = DGL_VERSAO_Global;
DGL_BLOG          = 'http://phobosfreeware.blogspot.com.br';
//----------------------------------------------------------
var
//------------------------------------------------------
DGL_EXE,
DGL_RAIZ:String;
//------------------------------------------------------

{FONTES - 02/03}
procedure CarregarFontes;
var
  Nome: string;
  RS: TResourceStream;
  Qtd: DWORD;
begin
  for Nome in ['RETRO_FONT', 'SEGOE_REGULAR', 'SEGOE_BOLD', 'SEGOE_LIGHT',
               'SEGOE_SEMILIGHT', 'SEGOE_BLACK', 'SEGOE_SEMIBOLD'] do
  begin
    RS := TResourceStream.Create(HInstance, Nome, RT_RCDATA);
    try
      Qtd := 0;
      AddFontMemResourceEx(RS.Memory, RS.Size, nil, @Qtd);
    finally
      RS.Free;
    end;
  end;
end;


{ADMIN PRIMEIRA EXECUCAO - 02/03}
function IsUserAnAdmin: BOOL; stdcall; external 'shell32.dll' name 'IsUserAnAdmin';

{ Substitui o antigo launcher.py: se o dos.ini ainda nao existe (primeira
  execucao) e o programa nao esta como administrador, reabre a si mesmo
  pedindo elevacao (UAC) e fecha esta instancia. Se o usuario negar o UAC,
  o programa segue abrindo normalmente. }
procedure ElevarSePrimeiraExecucao;
var
  Params: string;
  I: Integer;
begin
  if FileExists(ExtractFilePath(ParamStr(0)) + 'dos.ini') or IsUserAnAdmin then
    Exit;

  Params := '';
  for I := 1 to ParamCount do
    Params := Params + ' "' + ParamStr(I) + '"';

  if ShellExecute(0, 'runas', PChar(ParamStr(0)), PChar(Trim(Params)),
       PChar(ExtractFilePath(ParamStr(0))), SW_SHOWNORMAL) > 32 then
    Halt;
end;

begin
  {ADMIN PRIMEIRA EXECUCAO - 03/03}
  ElevarSePrimeiraExecucao;

  {FONTES - 03/03}
  CarregarFontes;

  Application.Initialize;
  Application.Title := 'DOS GAME LAUNCHER 3.0';
  DGL_EXE  := Copy(ExtractFileName(Application.ExeName), 1,
                   Length(ExtractFileName(Application.ExeName)) - 4);
  DGL_RAIZ := ExtractFilePath(Application.ExeName);

  VarGlobais(DGL_EXE, DGL_RAIZ, DGL_VERSAO, DGL_BLOG);

  Lang_Load;

  {ATUALIZACAO - 02/02}
  if not VerificarAtualizacao(DGL_VERSAO) then
    Exit;

  {SPLASH - 03/04}
  Form5_Splash := TForm5_Splash.Create(nil);
  try
    Form5_Splash.Show;
    Form5_Splash.Update;
    GProgressoImagens := Form5_Splash.Progresso;

    {IMAGENS EXTERNAS - 07/07}
    CarregarImagens;

    Application.CreateForm(TForm1_DGL, Form1_DGL);
  {CACHE IMAGENS FINAIS}
    PreRenderizarImagens;
  finally
    {SPLASH - 04/04}
    GProgressoImagens := nil;
    Form5_Splash.Free;
    Form5_Splash := nil;
  end;

  Application.Run;

end.
