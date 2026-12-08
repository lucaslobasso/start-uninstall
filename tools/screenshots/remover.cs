using System;using System.Windows.Forms;using System.Drawing;using System.IO;
class P{[STAThread]static void Main(string[] a){Application.EnableVisualStyles();
var f=new Form{Text="Fake Uninstall Test Uninstall",Width=460,Height=210,StartPosition=FormStartPosition.CenterScreen,FormBorderStyle=FormBorderStyle.FixedDialog,MaximizeBox=false,MinimizeBox=false,TopMost=true};
f.Controls.Add(new Label{Text="Are you sure you want to completely remove\r\nFake Uninstall Test and all of its components?",AutoSize=true,Left=20,Top=24,Font=new Font("Segoe UI",10)});
var y=new Button{Text="Yes",Left=240,Top=110,Width=80};var n=new Button{Text="No",Left=335,Top=110,Width=80};
y.Click+=(s,e)=>{try{File.AppendAllText(Path.Combine(Path.GetTempPath(),"fake-uninstall-marker.txt"),DateTime.Now+"\r\n");}catch{}f.Close();};n.Click+=(s,e)=>f.Close();
f.Controls.Add(y);f.Controls.Add(n);Application.Run(f);}}
