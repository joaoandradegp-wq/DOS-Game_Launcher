unit Language;

interface

uses SysUtils, Windows, IniFiles, Forms;

var
  // 0 = Automatico (idioma do Windows) | 1 = Portugues | 2 = English
  Language_Global: Integer = 0;

function  GetLanguageWin: String;
function  ActiveLang: Integer;
function  Lang_DGL(id:Integer):String;
procedure Lang_Load;
procedure Lang_Save;
procedure Lang_Apply(NewLang:Integer);

implementation

uses Unit1, MAP_Select, QUAKE_NameFun, Instalador;   {IDIOMA DO WINDOWS - 03/05}

//------------------------------------------------------------------------------
// Retorna o codigo ISO 639-1 do idioma do usuario no Windows ('pt', 'en', ...)
//------------------------------------------------------------------------------
function GetLanguageWin: String;   {IDIOMA DO WINDOWS - 04/05}
var
  Buf: array[0..9] of Char;
begin
  FillChar(Buf, SizeOf(Buf), 0);
  GetLocaleInfo(GetUserDefaultLangID, LOCALE_SISO639LANGNAME, Buf, Length(Buf));
  Result := LowerCase(String(Buf));
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function ActiveLang: Integer;
begin
  if (Language_Global = 1) or (Language_Global = 2) then
  begin
    Result := Language_Global;
    Exit;
  end;

  if GetLanguageWin = 'pt' then
  Result := 1
  else
  Result := 2;
end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
function Lang_DGL(id:Integer):String;
begin
Result:='';

if ActiveLang = 1 then
begin

  case id of
  0: begin
     //-----------------------------------------------------
     Form1_DGL.Menu_Arquivo.Caption:='Arquivo';
     Form1_DGL.Menu_Sair.Caption:='Sair';
     Form1_DGL.Menu_Opcoes.Caption:='Configurações';
     Form1_DGL.Menu_Debug.Caption:='Modo de Depuração';
     Form1_DGL.Menu_Firewall.Caption:='Regras de Firewall';
     Form1_DGL.Menu_Ajuda.Caption:='Ajuda';
     Form1_DGL.Menu_Site.Caption:='Site Oficial';
     Form1_DGL.Menu_Sobre.Caption:='Sobre...';
     Form1_DGL.popup_pasta.Caption:='&Diretório';
     Form1_DGL.config_menu.Caption:='&Configuração';
     Form1_DGL.popup_qsp.Caption:='Site Oficial QuakeSp&asm';
     //-----------------------------------------------------
     Form1_DGL.Menu_Idioma.Caption:='Idioma';
     Form1_DGL.Idioma_Auto.Caption:='Automático';
     Form1_DGL.Idioma_Por.Caption:='Português';
     Form1_DGL.Idioma_Eng.Caption:='English';
     Form1_DGL.Idioma_Auto.Checked:=(Language_Global = 0);
     Form1_DGL.Idioma_Por.Checked :=(Language_Global = 1);
     Form1_DGL.Idioma_Eng.Checked :=(Language_Global = 2);
     //-----------------------------------------------------
     Form1_DGL.Label_Name.Caption:='NOME:';
     //-----------------------------------------------------
     Form1_DGL.GroupIP.Caption:=' Rede Local ';
     Form1_DGL.Label3.Caption:='PORTA:';
     //-----------------------------------------------------
     Form1_DGL.Label_Sense.Caption:='SENSIBILIDADE';
     Form1_DGL.Label_DM.Caption:='COOPERATIVO';
     Form1_DGL.Label_Opcoes.Caption:='OPÇÕES';
     Form1_DGL.Label_QuakeServer.Caption:='SERVIDOR DEDICADO';
     Form1_DGL.check_single.Caption:='JOGAR';
     Form1_DGL.check_servidor.Caption:='CRIAR SERVIDOR';
     Form1_DGL.check_cliente.Caption:='CONECTAR EM UMA PARTIDA';
     //-----------------------------------------------------
     Form1_DGL.btn_start.Caption:='JOGAR';
     //-----------------------------------------------------
     end;
  1: Result:='Defina seu nome antes de iniciar!';
  2: Result:='GUERREIRO';
  3: Result:='CLÉRIGO';
  4: Result:='MAGO';
  5: Result:='INICIANDO...';
  6: Result:='Essa Expansão não possui o arquivo SETUP.EXE';
  7: Result:='Escolha sua Classe';
  8: Result:='Erro para encontrar o diretório em';
  9: Result:='Aguardando jogadores...';
 10: begin
     Form4_Select.label_episodio.Caption:='EPISÓDIO:';
     Form4_Select.label_capitulo.Caption:='CAPÍTULO:';
     end;
 11: Result:='Servidor';
 12: Result:='Porta';
 13: Result:='Depuração';
 14: Result:='JOGAR';
 15: Result:='SERVIDOR';
 16: Result:='Execute como Administrador para incluir as plataformas DosBox e ZDoom no Firewall do Windows.';
 17: Result:='Os serviços DGL foram incluídos no Firewall do Windows!';
 18: Result:='TECLADO';
 19: begin
     Form3_NameFun.Caption:='Opções';
     Form3_NameFun.Mensagem_SemNome.Caption:=' Nomes Personalizados';
     Form3_NameFun.Mensagem_SemSkin.Caption:=' Disponível apenas em Deathmatch';
     Form3_NameFun.Label1.Caption:='PRÉ-VISUALIZAÇÃO:';
     Form3_NameFun.btn_aplicar.Caption:='APLICAR';
     end;
 20: Result:='Sobre o';
 21: Result:='COOPERATIVO';
 22: Result:='Gostaria de simular uma sessão Multiplayer?';
 23: Result:='MODO DE DEPURAÇÃO';
 24: Result:='DOS Game Launcher é um projeto pessoal criado para jogar com alguns amigos, igual fazíamos na década de 90.'+#13+#10+#13+#10+
             'Espero que goste e se divirta!'+#13+#10+#13+#10+
             'Phobos.'+#13+#10+
             'JMBA Softwares, Brasil';
 25: Result:='Confirmação';
 26: Result:='Aviso';
 27: Result:='Erro';
 28: Result:='Informação';
 29: Result:='&Sim';
 30: Result:='&Não';
 31: Result:='&Cancelar';
 32: Result:='Esse é o arquivo do próprio jogo, selecione apenas MODS.';
 33: Result:='DESTREZA';
 34: Result:='ARMADURA';
 35: Result:='MAGIA';
 36: Result:='FORÇA';
 37: Result:='© 2026 JMBA Softwares. Todos os direitos reservados.';
 38: Result:='INICIANDO';
 {ATUALIZACAO TEXTOS - 01/02}
 39: Result:='ATUALIZANDO';
 40: Result:='Conectando...';
 41: Result:='Baixando atualização... %d%%  (%.1f / %.1f MB)';
 42: Result:='Baixando atualização... %.1f MB';
 43: Result:='Não foi possível verificar se há atualização.'+#13+#10+'Verifique sua conexão com a internet.';
 44: Result:='Há uma nova versão do DOS Game Launcher disponível.'+#13+#10+#13+#10+
             'Versão atual: %s'+#13+#10+
             'Nova versão: %s'+#13+#10+#13+#10+
             'Clique em OK para atualizar agora ou em Cancelar para fechar o programa.';
 45: Result:='Atualização';
 46: Result:='Não foi possível baixar a atualização.'+#13+#10+'Verifique sua conexão e tente novamente.';
 47: Result:='Não foi possível abrir o instalador:';
 48: Result:='INSTALAR';
 49: Result:='ATUALIZAR';
 50: Result:='BAIXANDO';
 51: Result:='INSTALANDO';
 52: Result:='Não foi possível obter a lista de jogos no GitHub.';
 53: Result:='Este jogo ainda não tem link de download.';
 54: Result:='Falha no download (link principal e backup).';
 55: Result:='Falha na instalação:';
 56: Result:='O ZIP foi extraído, mas faltam arquivos:';
 57: Result:='A atualização apaga a pasta do jogo, incluindo os saves. Continuar?';
 58: Result:='Há uma instalação em andamento. Cancelar e sair?';
  {PHOBOS MODE - 01/02}
 59: Result:='Senha:';
 60: Result:='Senha incorreta.';
 end;

end
else
begin

  case id of
  0: begin
     //-----------------------------------------------------
     Form1_DGL.Menu_Arquivo.Caption:='File';
     Form1_DGL.Menu_Sair.Caption:='Exit';
     Form1_DGL.Menu_Opcoes.Caption:='Settings';
     Form1_DGL.Menu_Debug.Caption:='Debug Mode';
     Form1_DGL.Menu_Firewall.Caption:='Firewall Rules';
     Form1_DGL.Menu_Ajuda.Caption:='Help';
     Form1_DGL.Menu_Site.Caption:='Official Site';
     Form1_DGL.Menu_Sobre.Caption:='About...';
     Form1_DGL.popup_pasta.Caption:='&Folder';
     Form1_DGL.config_menu.Caption:='&Configuration File';
     Form1_DGL.popup_qsp.Caption:='QuakeSp&asm Official Site';
     //-----------------------------------------------------
     Form1_DGL.Menu_Idioma.Caption:='Language';
     Form1_DGL.Idioma_Auto.Caption:='Automatic';
     Form1_DGL.Idioma_Por.Caption:='Português';
     Form1_DGL.Idioma_Eng.Caption:='English';
     Form1_DGL.Idioma_Auto.Checked:=(Language_Global = 0);
     Form1_DGL.Idioma_Por.Checked :=(Language_Global = 1);
     Form1_DGL.Idioma_Eng.Checked :=(Language_Global = 2);
     //-----------------------------------------------------
     Form1_DGL.Label_Name.Caption:='NAME:';
     //-----------------------------------------------------
     Form1_DGL.GroupIP.Caption:=' Local Network ';
     Form1_DGL.Label3.Caption:='PORT:';
     //-----------------------------------------------------
     Form1_DGL.Label_Sense.Caption:='MOUSE SENSITIVITY';
     Form1_DGL.Label_DM.Caption:='COOPERATIVE';
     Form1_DGL.Label_Opcoes.Caption:='OPTIONS';
     Form1_DGL.Label_QuakeServer.Caption:='DEDICATED SERVER';
     Form1_DGL.check_single.Caption:='SINGLE PLAYER';
     Form1_DGL.check_servidor.Caption:='CREATE A SERVER';
     Form1_DGL.check_cliente.Caption:='CONNECT TO A GAME SERVER';
     //-----------------------------------------------------
     Form1_DGL.btn_start.Caption:='PLAY';
     //-----------------------------------------------------
     end;
  1: Result:='Define your player name before you start!';
  2: Result:='FIGHTER';
  3: Result:='CLERIC';
  4: Result:='MAGE';
  5: Result:='STARTING...';
  6: Result:='This Expansion has no SETUP.EXE file.';
  7: Result:='Choose your Class';
  8: Result:='Could not find the directory at';
  9: Result:='Waiting for players...';
 10: begin
     Form4_Select.label_episodio.Caption:='EPISODE:';
     Form4_Select.label_capitulo.Caption:='LEVEL:';
     end;
 11: Result:='Server';
 12: Result:='Port';
 13: Result:='Debug';
 14: Result:='PLAY';
 15: Result:='SERVER ADDRESS';
 16: Result:='Run as Administrator to include DGL Services in Windows Firewall.';
 17: Result:='The DGL Services were included in Windows Firewall!';
 18: Result:='KEYBOARD';
 19: begin
     Form3_NameFun.Caption:='Options';
     Form3_NameFun.Mensagem_SemNome.Caption:=' NameFun List';
     Form3_NameFun.Mensagem_SemSkin.Caption:=' Available only in DeathMatch';
     Form3_NameFun.Label1.Caption:='PREVIEW:';
     Form3_NameFun.btn_aplicar.Caption:='APPLY';
     end;
 20: Result:='About';
 21: Result:='COOPERATIVE';
 22: Result:='Would you like to simulate a Multiplayer session?';
 23: Result:='DEBUG MODE';
 24: Result:='DOS Game Launcher is a personal project I made to play with some friends like in the 90s.'+#13+#10+#13+#10+
             'I hope you enjoy it!'+#13+#10+#13+#10+
             'Phobos.'+#13+#10+
             'JMBA Softwares, Brazil.';
 25: Result:='Confirmation';
 26: Result:='Warning';
 27: Result:='Error';
 28: Result:='Information';
 29: Result:='&Yes';
 30: Result:='&No';
 31: Result:='&Cancel';
 32: Result:='This is a game file. Please select MOD files only.';
 33: Result:='SPEED';
 34: Result:='ARMOR';
 35: Result:='MAGIC';
 36: Result:='STRENGTH';
 37: Result:='© 2026 JMBA Softwares. All rights reserved.';
 38: Result:='STARTING';
 {ATUALIZACAO TEXTOS - 02/02}
 39: Result:='UPDATING';
 40: Result:='Connecting...';
 41: Result:='Downloading update... %d%%  (%.1f / %.1f MB)';
 42: Result:='Downloading update... %.1f MB';
 43: Result:='Could not check for updates.'+#13+#10+'Please check your internet connection.';
 44: Result:='A new version of DOS Game Launcher is available.'+#13+#10+#13+#10+
             'Current version: %s'+#13+#10+
             'New version: %s'+#13+#10+#13+#10+
             'Click OK to update now or Cancel to close the program.';
 45: Result:='Update';
 46: Result:='Could not download the update.'+#13+#10+'Please check your connection and try again.';
 47: Result:='Could not open the installer:';
 48: Result:='INSTALL';
 49: Result:='UPDATE';
 50: Result:='DOWNLOADING';
 51: Result:='INSTALLING';
 52: Result:='Could not get the game list from GitHub.';
 53: Result:='This game has no download link yet.';
 54: Result:='Download failed (main and backup links).';
 55: Result:='Installation failed:';
 56: Result:='The ZIP was extracted, but files are missing:';
 57: Result:='Updating deletes the game folder, including saves. Continue?';
 58: Result:='An installation is in progress. Cancel and exit?';
  {PHOBOS MODE - 02/02}
 59: Result:='Password:';
 60: Result:='Wrong password.';
 end;

end;

end;
//------------------------------------------------------------------------------
// Persistencia da escolha do usuario (dos.ini, secao [DOS], chave LANGUAGE)
//------------------------------------------------------------------------------
procedure Lang_Load;
var
Arquivo_INI:TIniFile;
begin
Arquivo_INI:=TIniFile.Create(ExtractFilePath(Application.ExeName)+'dos.ini');
  try
  Language_Global:=Arquivo_INI.ReadInteger('DOS','LANGUAGE',0);
  finally
  Arquivo_INI.Free;
  end;

  if (Language_Global < 0) or (Language_Global > 2) then
  Language_Global:=0;
end;
//------------------------------------------------------------------------------
procedure Lang_Save;
var
Arquivo_INI:TIniFile;
begin
Arquivo_INI:=TIniFile.Create(ExtractFilePath(Application.ExeName)+'dos.ini');
  try
  Arquivo_INI.WriteInteger('DOS','LANGUAGE',Language_Global);
  finally
  Arquivo_INI.Free;
  end;
end;
//------------------------------------------------------------------------------
// Troca o idioma em tempo de execucao (menu Configuracoes > Idioma).
// Os captions que mudam durante o uso (botao INICIAR, TECLADO, COOPERATIVO,
// LAN/SERVIDOR e a barra de status) sao guardados antes e traduzidos depois,
// para nao voltarem ao estado inicial.
// Os outros forms sao abertos em modo modal e pegam o idioma ao abrir.
//------------------------------------------------------------------------------
procedure Lang_Apply(NewLang:Integer);
var
sStart,sDM,sCtl,sLan,sStatus:String;
oStart,oWait,oCtl,oLan,oPort:String;
begin

  if Form1_DGL = nil then
  begin
  Language_Global:=NewLang;
  Lang_Save;
  Exit;
  end;

//-----------------------------------------------------
{TEXTOS DO IDIOMA ANTERIOR}
oStart:=Lang_DGL(14);
oWait :=Lang_DGL(5);
oCtl  :=Lang_DGL(18);
oLan  :=Lang_DGL(15)+':';
oPort :=Lang_DGL(12);
//-----------------------------------------------------
{GUARDA OS CAPTIONS QUE MUDAM DURANTE O USO}
sStart :=Form1_DGL.btn_start.Caption;
sDM    :=Form1_DGL.Label_DM.Caption;
sCtl   :=Form1_DGL.Label_Controle.Caption;
sLan   :=Form1_DGL.Label2.Caption;
sStatus:=Form1_DGL.StatusBar1.Panels[1].Text;
//-----------------------------------------------------
{TROCA O IDIOMA, GRAVA A ESCOLHA E REAPLICA NO FORM PRINCIPAL}
Language_Global:=NewLang;
Lang_Save;
Lang_DGL(0);
//-----------------------------------------------------
{BOTAO INICIAR}
  if sStart = oWait then
  Form1_DGL.btn_start.Caption:=Lang_DGL(5)
  else
  if Pos(oStart,sStart) = 1 then
  Form1_DGL.btn_start.Caption:=Lang_DGL(14)+Copy(sStart,Length(oStart)+1,MaxInt)
  else
  Form1_DGL.btn_start.Caption:=sStart;
  AtualizarBotaoJogo(id);
//-----------------------------------------------------
{DEATHMATCH - O Lang_DGL(0) VOLTA PARA "COOPERATIVO"}
  if sDM = 'DEATHMATCH' then
  Form1_DGL.Label_DM.Caption:=sDM;
//-----------------------------------------------------
{TECLADO / MOUSE}
  if (sCtl = oCtl) or (sCtl = 'TECLADO') then
  Form1_DGL.Label_Controle.Caption:=Lang_DGL(18);
//-----------------------------------------------------
{LAN / SERVIDOR}
  if sLan = oLan then
  Form1_DGL.Label2.Caption:=Lang_DGL(15)+':';
//-----------------------------------------------------
{BARRA DE STATUS: "Online - Porta 27500"}
  if (Pos(oPort,sStatus) > 0) then
  Form1_DGL.StatusBar1.Panels[1].Text:=StringReplace(sStatus,oPort,Lang_DGL(12),[]);
//-----------------------------------------------------

end;
//------------------------------------------------------------------------------
//------------------------------------------------------------------------------
end.
