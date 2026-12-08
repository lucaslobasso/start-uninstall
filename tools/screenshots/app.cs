using System;using System.Windows.Forms;using System.Drawing;
class P{[STAThread]static void Main(){Application.EnableVisualStyles();var f=new Form{Text="Fake Uninstall Test",Width=420,Height=200,StartPosition=FormStartPosition.CenterScreen};f.Controls.Add(new Label{Text="A harmless test app.",AutoSize=true,Left=20,Top=20});Application.Run(f);}}
