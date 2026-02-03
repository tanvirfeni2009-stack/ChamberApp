import React, { useState, useEffect, useRef } from 'react';
import { 
  LayoutDashboard, Users, Briefcase, Calendar, FileText, Settings, 
  LogOut, Plus, Lock, UserCircle, Search, Bell, Printer, 
  Sparkles, Download, Scale, ArrowRight, ShieldCheck, ChevronDown,
  X, Mail, Phone, MapPin, CreditCard, Receipt, CheckCircle2, AlertCircle, Gavel
} from 'lucide-react';
import { initializeApp } from 'firebase/app';
import { 
  getFirestore, collection, addDoc, onSnapshot, doc, 
  getDoc, setDoc, query, serverTimestamp, updateDoc 
} from 'firebase/firestore';
import { 
  getAuth, signInAnonymously, signInWithCustomToken, onAuthStateChanged 
} from 'firebase/auth';

// --- Firebase Initialization ---
const firebaseConfig = JSON.parse(__firebase_config);
const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);
const appId = typeof __app_id !== 'undefined' ? __app_id : 'moushumi-rahman-law-pro-v3';

// --- Hierarchy Configuration ---
const DIVISIONS = ["High Court Division", "Appellate Division"];
const HIERARCHY = {
  "High Court Division": {
    categories: ["Civil Appeal", "Civil Revision", "Criminal Cases (HD)", "Original Case", "Writ Cases"],
    typeMapping: {
      "Civil Appeal": ["First Appeal", "First Misc Appeal", "Second Appeal", "Second Misc Appeal", "Transfer Appeal", "First Appeal Tender"],
      "Civil Revision": ["Civil Revision", "Civil Rule", "Civil Revision (Violation)"],
      "Criminal Cases (HD)": ["Criminal Appeal", "Criminal Revision", "Criminal Misc Case", "Death Reference", "Criminal Appeal (Jail)"],
      "Original Case": ["Admiralty Suit", "Company Matter", "Divorce Suit", "Income Tax Reference"],
      "Writ Cases": ["Writ Petition", "Writ Rule", "Public Interest Litigation"]
    }
  },
  "Appellate Division": {
    categories: ["Civil Matter", "Criminal Matter"],
    typeMapping: {
      "Civil Matter": ["Civil Petition", "Civil Appeal", "Civil Review Petition", "Civil Misc Petition"],
      "Criminal Matter": ["Criminal Petition", "Criminal Appeal", "Criminal Review Petition", "Criminal Misc Petition"]
    }
  }
};

// --- UI Components ---
const Button = ({ children, onClick, variant = 'primary', className = '', type = 'button' }) => {
  const variants = {
    primary: 'bg-indigo-600 hover:bg-indigo-700 text-white shadow-md',
    secondary: 'bg-slate-800 hover:bg-slate-900 text-white',
    success: 'bg-emerald-600 hover:bg-emerald-700 text-white',
    danger: 'bg-rose-600 hover:bg-rose-700 text-white',
    outline: 'border-2 border-slate-200 hover:bg-slate-50 text-slate-700'
  };
  return (
    <button type={type} onClick={onClick} className={`px-5 py-2.5 rounded-xl font-semibold transition-all flex items-center justify-center gap-2 active:scale-95 ${variants[variant]} ${className}`}>
      {children}
    </button>
  );
};

const Card = ({ children, className = "" }) => (
  <div className={`bg-white rounded-2xl shadow-sm border border-slate-200 overflow-hidden ${className}`}>{children}</div>
);

// --- Main Application ---
export default function App() {
  const [showSplash, setShowSplash] = useState(true);
  const [user, setUser] = useState(null);
  const [isAuth, setIsAuth] = useState(false);
  const [activeTab, setActiveTab] = useState('dashboard');
  const [clients, setClients] = useState([]);
  const [cases, setCases] = useState([]);
  const [selectedCaseForInvoice, setSelectedCaseForInvoice] = useState(null);
  const [settings, setSettings] = useState({ 
    adminUser: 'admin', 
    adminPass: 'admin123',
    chamberName: 'Moushumi Rahman & Associates',
    address: 'Supreme Court Bar Association Building, Dhaka',
    phone: '+880 1XXX-XXXXXX',
    email: 'contact@moushumirahman.law',
    website: 'www.moushumirahman.law'
  });

  useEffect(() => {
    setTimeout(() => setShowSplash(false), 2500);
    const initAuth = async () => {
      if (typeof __initial_auth_token !== 'undefined' && __initial_auth_token) {
        await signInWithCustomToken(auth, __initial_auth_token);
      } else {
        await signInAnonymously(auth);
      }
    };
    initAuth();
    const unsub = onAuthStateChanged(auth, setUser);
    return () => unsub();
  }, []);

  useEffect(() => {
    if (!user) return;
    onSnapshot(collection(db, 'artifacts', appId, 'public', 'data', 'clients'), (s) => setClients(s.docs.map(d => ({ id: d.id, ...d.data() }))));
    onSnapshot(collection(db, 'artifacts', appId, 'public', 'data', 'cases'), (s) => setCases(s.docs.map(d => ({ id: d.id, ...d.data() }))));
  }, [user]);

  if (showSplash) return <SplashScreen />;
  if (!isAuth) return <LoginScreen onLogin={() => setIsAuth(true)} adminSettings={settings} />;

  return (
    <div className="min-h-screen bg-[#f8fafc] flex">
      {/* Sidebar */}
      <aside className="w-72 bg-slate-900 flex flex-col fixed h-full z-50">
        <div className="p-8">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 bg-indigo-500 rounded-xl flex items-center justify-center text-white shadow-lg shadow-indigo-500/30">
              <Scale size={24} />
            </div>
            <div>
              <h1 className="text-white font-bold text-lg leading-tight">MR Law</h1>
              <p className="text-slate-400 text-[10px] uppercase tracking-widest font-bold">Supreme Court</p>
            </div>
          </div>
        </div>
        <nav className="flex-1 px-4 space-y-2 overflow-y-auto">
          <NavItem icon={<LayoutDashboard size={20}/>} label="Dashboard" active={activeTab === 'dashboard'} onClick={() => setActiveTab('dashboard')} />
          <NavItem icon={<Briefcase size={20}/>} label="Case Records" active={activeTab === 'cases'} onClick={() => setActiveTab('cases')} />
          <NavItem icon={<Receipt size={20}/>} label="Finance" active={activeTab === 'finance'} onClick={() => setActiveTab('finance')} />
          <NavItem icon={<Users size={20}/>} label="Client Registry" active={activeTab === 'clients'} onClick={() => setActiveTab('clients')} />
          <NavItem icon={<Sparkles size={20}/>} label="AI Assistant" active={activeTab === 'ai'} onClick={() => setActiveTab('ai')} />
          <NavItem icon={<Settings size={20}/>} label="Settings" active={activeTab === 'settings'} onClick={() => setActiveTab('settings')} />
        </nav>
        <div className="p-6 border-t border-slate-800">
          <button onClick={() => setIsAuth(false)} className="w-full flex items-center gap-3 px-4 py-3 text-rose-400 hover:bg-rose-400/10 rounded-xl transition-all font-semibold">
            <LogOut size={20}/> <span>Sign Out</span>
          </button>
        </div>
      </aside>

      <div className="flex-1 ml-72">
        <header className="h-20 bg-white/80 backdrop-blur-md border-b sticky top-0 z-40 px-10 flex items-center justify-between">
          <h2 className="text-xl font-black text-slate-800 capitalize">{activeTab.replace('-', ' ')}</h2>
          <div className="flex items-center gap-4">
             <div className="w-10 h-10 rounded-2xl bg-indigo-600 text-white flex items-center justify-center font-bold">A</div>
          </div>
        </header>
        <main className="p-10 max-w-7xl mx-auto">
          {activeTab === 'dashboard' && <Dashboard cases={cases} clients={clients} onPrint={setSelectedCaseForInvoice} />}
          {activeTab === 'cases' && <CaseManagement cases={cases} db={db} appId={appId} onPrint={setSelectedCaseForInvoice} />}
          {activeTab === 'finance' && <FinanceView cases={cases} onPrint={setSelectedCaseForInvoice} db={db} appId={appId} />}
          {activeTab === 'ai' && <AIAssistant />}
          {activeTab === 'clients' && <ClientRegistry clients={clients} db={db} appId={appId} />}
          {activeTab === 'settings' && <SettingsPanel settings={settings} setSettings={setSettings} />}
        </main>
      </div>

      {selectedCaseForInvoice && (
        <InvoiceModal 
          caseData={selectedCaseForInvoice} 
          settings={settings} 
          onClose={() => setSelectedCaseForInvoice(null)} 
          onUpdateCase={async (updatedData) => {
            const caseDoc = doc(db, 'artifacts', appId, 'public', 'data', 'cases', selectedCaseForInvoice.id);
            await updateDoc(caseDoc, updatedData);
          }}
        />
      )}
    </div>
  );
}

// --- Login Screen with Lawful Symbol ---
function LoginScreen({ onLogin, adminSettings }) {
  const [creds, setCreds] = useState({ u: '', p: '' });
  const submit = (e) => {
    e.preventDefault();
    if (creds.u === adminSettings.adminUser && creds.p === adminSettings.adminPass) onLogin();
  };
  return (
    <div className="min-h-screen bg-slate-50 flex items-center justify-center p-6 bg-[url('https://www.transparenttextures.com/patterns/cubes.png')]">
      <div className="max-w-md w-full">
        {/* Lawful Symbol Header */}
        <div className="text-center mb-8">
          <div className="inline-flex items-center justify-center w-24 h-24 bg-slate-900 rounded-full shadow-2xl border-4 border-indigo-600/20 mb-6 group transition-transform hover:scale-105 duration-500">
            <Scale size={48} className="text-indigo-500 group-hover:rotate-12 transition-transform" />
          </div>
          <h1 className="text-3xl font-black text-slate-900 tracking-tighter uppercase mb-1">
            {adminSettings.chamberName.split(' ')[0]} <span className="text-indigo-600">Law Pro</span>
          </h1>
          <div className="flex items-center justify-center gap-2">
            <div className="h-[2px] w-8 bg-indigo-600"></div>
            <p className="text-slate-500 font-bold text-[11px] uppercase tracking-[0.2em]">Chamber Management System</p>
            <div className="h-[2px] w-8 bg-indigo-600"></div>
          </div>
        </div>

        <Card className="p-10 border-none shadow-[0_20px_50px_rgba(0,0,0,0.1)] bg-white/80 backdrop-blur-xl">
          <div className="flex items-center gap-3 mb-8 border-b border-slate-100 pb-4">
            <ShieldCheck size={20} className="text-emerald-500" />
            <h2 className="text-slate-800 text-sm font-black uppercase tracking-widest">Secure Access Portal</h2>
          </div>
          
          <form onSubmit={submit} className="space-y-6">
            <div className="space-y-1.5">
              <label className="text-[10px] font-black text-slate-400 uppercase ml-1">Account Identifier</label>
              <div className="relative">
                <UserCircle className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400" size={18} />
                <input 
                  className="w-full bg-slate-50 border border-slate-200 rounded-2xl pl-12 pr-5 py-4 text-slate-800 font-bold outline-none focus:border-indigo-600 focus:bg-white transition-all shadow-sm" 
                  placeholder="Username" 
                  onChange={e => setCreds({...creds, u: e.target.value})} 
                  required 
                />
              </div>
            </div>

            <div className="space-y-1.5">
              <label className="text-[10px] font-black text-slate-400 uppercase ml-1">Access Key</label>
              <div className="relative">
                <Lock className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400" size={18} />
                <input 
                  type="password" 
                  className="w-full bg-slate-50 border border-slate-200 rounded-2xl pl-12 pr-5 py-4 text-slate-800 font-bold outline-none focus:border-indigo-600 focus:bg-white transition-all shadow-sm" 
                  placeholder="Password" 
                  onChange={e => setCreds({...creds, p: e.target.value})} 
                  required 
                />
              </div>
            </div>

            <Button type="submit" className="w-full py-4 text-sm font-black uppercase tracking-widest mt-2 group">
              Verify Credentials <ArrowRight size={18} className="group-hover:translate-x-1 transition-transform" />
            </Button>
          </form>

          <div className="mt-8 text-center border-t border-slate-50 pt-6">
            <p className="text-[9px] text-slate-400 font-bold uppercase tracking-widest">
              Authorized Personnel Only • &copy; {new Date().getFullYear()} Moushumi Rahman
            </p>
          </div>
        </Card>
      </div>
    </div>
  );
}

// --- Finance View ---
function FinanceView({ cases, onPrint, db, appId }) {
  const [searchTerm, setSearchTerm] = useState('');
  
  const filteredCases = cases.filter(c => 
    c.caseNumber?.toLowerCase().includes(searchTerm.toLowerCase()) || 
    c.petitioner?.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center mb-6">
        <div>
          <h3 className="text-2xl font-black text-slate-800">Finance & Invoicing</h3>
          <p className="text-slate-500 font-medium">Professional billing and payment management</p>
        </div>
        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" size={18} />
          <input 
            type="text" 
            placeholder="Search Case/Client..." 
            className="pl-10 pr-4 py-2 bg-white border border-slate-200 rounded-xl outline-none focus:border-indigo-600 w-64"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
          />
        </div>
      </div>

      <Card className="p-0 overflow-hidden">
        <table className="w-full text-left">
          <thead className="bg-slate-900 text-white text-[10px] uppercase font-black tracking-widest">
            <tr>
              <th className="p-6">Case Ref</th>
              <th className="p-6">Client Name</th>
              <th className="p-6">Payment Status</th>
              <th className="p-6">Total Due</th>
              <th className="p-6 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y">
            {filteredCases.length > 0 ? filteredCases.map(c => {
              const total = parseFloat(c.totalBill || 0);
              const paid = parseFloat(c.advancePaid || 0);
              const due = total - paid;
              const isPaid = total > 0 && due <= 0;

              return (
                <tr key={c.id} className="text-sm font-bold hover:bg-slate-50 transition-colors">
                  <td className="p-6">
                    <div className="text-indigo-600 font-black">{c.caseNumber}/{c.year}</div>
                    <div className="text-[10px] text-slate-400 uppercase tracking-tighter">{c.caseType}</div>
                  </td>
                  <td className="p-6 text-slate-700">{c.petitioner || 'N/A'}</td>
                  <td className="p-6">
                    {isPaid ? (
                      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-100 text-emerald-700 text-[10px] uppercase font-black">
                        <CheckCircle2 size={12} /> Paid
                      </span>
                    ) : (
                      <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-rose-100 text-rose-700 text-[10px] uppercase font-black">
                        <AlertCircle size={12} /> Unpaid
                      </span>
                    )}
                  </td>
                  <td className="p-6 font-black text-slate-900">
                    ৳ {due.toLocaleString()}
                  </td>
                  <td className="p-6 text-right">
                    <Button variant="outline" className="text-xs py-1.5" onClick={() => onPrint(c)}>
                      <Printer size={14} /> Create Invoice
                    </Button>
                  </td>
                </tr>
              );
            }) : (
              <tr>
                <td colSpan="5" className="p-12 text-center text-slate-400 font-medium italic">No financial records found.</td>
              </tr>
            )}
          </tbody>
        </table>
      </Card>
    </div>
  );
}

// --- Invoice Modal (Fixed for 1 Page Print) ---
function InvoiceModal({ caseData, settings, onClose, onUpdateCase }) {
  const [billData, setBillData] = useState({
    totalBill: caseData.totalBill || 0,
    advancePaid: caseData.advancePaid || 0,
    memo: caseData.memo || 'Legal consultancy and representation services.'
  });

  const printRef = useRef();

  const handleUpdate = async () => {
    await onUpdateCase(billData);
  };

  const handlePrint = () => {
    const printContent = printRef.current.innerHTML;
    const win = window.open('', '', 'height=900,width=800');
    win.document.write(`
      <html>
        <head>
          <title>Invoice_${caseData.caseNumber}</title>
          <script src="https://cdn.tailwindcss.com"></script>
          <style>
            @page { 
              size: A4; 
              margin: 10mm; 
            }
            body { 
              font-family: 'Inter', sans-serif; 
              -webkit-print-color-adjust: exact;
              margin: 0;
              padding: 0;
              height: 100%;
              overflow: hidden;
            }
            .invoice-container {
              max-height: 270mm;
              overflow: hidden;
              box-sizing: border-box;
            }
            @media print {
              .no-print { display: none; }
              html, body { height: 100%; }
            }
          </style>
        </head>
        <body>
          <div class="invoice-container">
            ${printContent}
          </div>
        </body>
      </html>
    `);
    win.document.close();
    setTimeout(() => {
      win.print();
      win.close();
    }, 500);
  };

  const due = parseFloat(billData.totalBill) - parseFloat(billData.advancePaid);

  return (
    <div className="fixed inset-0 bg-slate-900/80 backdrop-blur-sm z-[100] flex items-center justify-center p-4">
      <Card className="max-w-4xl w-full flex flex-row h-[90vh]">
        {/* Editor Sidebar */}
        <div className="w-80 bg-slate-50 border-r p-8 flex flex-col gap-6 overflow-y-auto">
          <div className="space-y-1">
            <h3 className="font-black text-slate-800 text-lg uppercase tracking-tight">Invoice Editor</h3>
            <p className="text-xs text-slate-500 font-medium">Professional Billing</p>
          </div>

          <FormInput label="Total Amount (৳)" type="number" value={billData.totalBill} onChange={v => setBillData({...billData, totalBill: v})} />
          <FormInput label="Advance Paid (৳)" type="number" value={billData.advancePaid} onChange={v => setBillData({...billData, advancePaid: v})} />
          <div className="space-y-2">
            <label className="text-[11px] font-black text-slate-500 uppercase">Service Memo</label>
            <textarea 
              className="w-full bg-white border-2 border-slate-200 rounded-xl p-3 text-sm font-bold outline-none focus:border-indigo-600 h-20"
              value={billData.memo}
              onChange={e => setBillData({...billData, memo: e.target.value})}
            />
          </div>

          <div className="mt-auto space-y-3">
            <Button onClick={handleUpdate} className="w-full">Save Data</Button>
            <Button variant="outline" onClick={onClose} className="w-full">Close</Button>
          </div>
        </div>

        {/* Invoice Preview */}
        <div className="flex-1 flex flex-col bg-white overflow-hidden">
          <div className="p-4 border-b flex justify-between items-center bg-white shadow-sm z-10">
            <div className="flex items-center gap-2 text-indigo-600 font-black uppercase text-xs">
              <CheckCircle2 size={14} /> LIVE PREVIEW (1 PAGE)
            </div>
            <Button variant="secondary" onClick={handlePrint} className="py-2">
              <Printer size={18}/> Print (A4)
            </Button>
          </div>

          <div className="flex-1 overflow-y-auto p-6" ref={printRef}>
            <div className="max-w-[700px] mx-auto p-8 bg-white relative">
              {/* Header - Compact */}
              <div className="flex justify-between items-start border-b-4 border-slate-900 pb-6">
                <div className="space-y-1">
                  <h1 className="text-2xl font-black text-slate-900 tracking-tighter uppercase">{settings.chamberName}</h1>
                  <p className="text-[9px] font-black text-slate-500 uppercase tracking-widest leading-tight">Advocate, Supreme Court of Bangladesh</p>
                  <div className="pt-3 space-y-0.5">
                    <div className="flex items-center gap-2 text-[9px] font-bold text-slate-600"><MapPin size={10} className="text-slate-400"/> {settings.address}</div>
                    <div className="flex items-center gap-2 text-[9px] font-bold text-slate-600"><Phone size={10} className="text-slate-400"/> {settings.phone}</div>
                    <div className="flex items-center gap-2 text-[9px] font-bold text-slate-600"><Mail size={10} className="text-slate-400"/> {settings.email}</div>
                  </div>
                </div>
                <div className="text-right">
                  <div className="bg-slate-900 text-white px-4 py-1.5 text-lg font-black uppercase tracking-widest inline-block mb-3">INVOICE</div>
                  <div className="text-[10px] font-black text-slate-900 uppercase">#INV-{caseData.caseNumber}-{caseData.year}</div>
                  <div className="text-[10px] font-bold text-slate-500 uppercase">{new Date().toLocaleDateString('en-GB', { day: '2-digit', month: 'long', year: 'numeric' })}</div>
                </div>
              </div>

              {/* Bill Info - Compact */}
              <div className="grid grid-cols-2 gap-8 py-6">
                <div className="space-y-2">
                  <h4 className="text-[9px] font-black text-slate-400 uppercase border-b border-slate-100 pb-0.5 tracking-widest">Client</h4>
                  <p className="text-[13px] font-black text-slate-900 uppercase">{caseData.petitioner || 'Valued Client'}</p>
                  <p className="text-[9px] font-medium text-slate-500 uppercase">Sub: {caseData.caseType}</p>
                </div>
                <div className="space-y-2">
                  <h4 className="text-[9px] font-black text-slate-400 uppercase border-b border-slate-100 pb-0.5 tracking-widest">Reference</h4>
                  <div className="text-[10px] font-black text-slate-900 uppercase">Case: {caseData.caseNumber}/{caseData.year}</div>
                  <div className="text-[9px] font-bold text-slate-600 uppercase">{caseData.division}</div>
                </div>
              </div>

              {/* Table - Optimized spacing */}
              <div className="mt-2">
                <table className="w-full border-collapse">
                  <thead>
                    <tr className="bg-slate-50 border-y-2 border-slate-900">
                      <th className="text-left text-[10px] font-black uppercase p-3 tracking-widest">Service Description</th>
                      <th className="text-right text-[10px] font-black uppercase p-3 tracking-widest">Amount (BDT)</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    <tr>
                      <td className="p-3 py-6">
                        <p className="text-[13px] font-bold text-slate-800 leading-snug">{billData.memo}</p>
                        <p className="text-[9px] text-slate-400 font-medium mt-1 uppercase italic">{caseData.category}</p>
                      </td>
                      <td className="p-3 text-right text-[13px] font-black text-slate-900">৳ {parseFloat(billData.totalBill).toLocaleString()}</td>
                    </tr>
                  </tbody>
                </table>
              </div>

              {/* Totals - Compact */}
              <div className="mt-6 flex justify-end">
                <div className="w-64 space-y-2">
                  <div className="flex justify-between items-center text-[11px] font-bold text-slate-500 uppercase px-1">
                    <span>Subtotal</span>
                    <span>৳ {parseFloat(billData.totalBill).toLocaleString()}</span>
                  </div>
                  <div className="flex justify-between items-center text-[11px] font-bold text-emerald-600 uppercase px-1">
                    <span>Advance</span>
                    <span>- ৳ {parseFloat(billData.advancePaid).toLocaleString()}</span>
                  </div>
                  <div className="flex justify-between items-center bg-slate-900 text-white p-3 rounded-lg">
                    <span className="text-[9px] font-black uppercase tracking-widest">Net Due</span>
                    <span className="text-base font-black">৳ {due.toLocaleString()}</span>
                  </div>
                </div>
              </div>

              {/* Terms - Mini */}
              <div className="mt-10 grid grid-cols-2 gap-8 border-t border-slate-100 pt-6">
                <div>
                  <h4 className="text-[9px] font-black text-slate-900 uppercase tracking-widest mb-2">Payment Info</h4>
                  <p className="text-[8px] font-bold text-slate-500 uppercase leading-relaxed">
                    Account: Moushumi Rahman<br/>
                    Bank: Dhaka Bank Limited<br/>
                    SCBA Branch, Dhaka.
                  </p>
                </div>
                <div>
                  <h4 className="text-[9px] font-black text-slate-900 uppercase tracking-widest mb-2">Terms</h4>
                  <p className="text-[8px] font-medium text-slate-400 uppercase leading-relaxed">
                    1. Professional fees are for listed services only.<br/>
                    2. Receipt valid only upon realization of payment.
                  </p>
                </div>
              </div>

              {/* Signature - Compact */}
              <div className="mt-12 flex justify-between items-end">
                <div className="text-center">
                  <div className="w-24 h-px bg-slate-200 mb-1"></div>
                  <p className="text-[8px] font-black uppercase text-slate-400">Recipient</p>
                </div>
                <div className="text-center">
                  <div className="italic font-serif text-slate-900 text-[11px] mb-1">Moushumi Rahman</div>
                  <div className="w-40 h-px bg-slate-900 mb-1"></div>
                  <p className="text-[8px] font-black uppercase text-slate-900">Advocate Signature</p>
                </div>
              </div>

              {/* Background Icon */}
              <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 opacity-[0.02] pointer-events-none">
                <Scale size={280} />
              </div>
            </div>
          </div>
        </div>
      </Card>
    </div>
  );
}

// --- Auxiliary Components ---

function SplashScreen() {
  return (
    <div className="fixed inset-0 bg-slate-900 flex flex-col items-center justify-center z-[100] animate-in fade-in duration-500">
      <Scale size={80} className="text-indigo-500 animate-bounce" />
      <h1 className="mt-8 text-3xl font-black text-white tracking-tighter uppercase">Moushumi Rahman</h1>
      <p className="text-indigo-400 font-bold tracking-[0.3em] text-xs mt-2 uppercase">Law Chamber Management</p>
    </div>
  );
}

function NavItem({ icon, label, active, onClick }) {
  return (
    <button onClick={onClick} className={`w-full flex items-center gap-4 px-5 py-3.5 rounded-2xl text-sm font-bold transition-all ${active ? 'bg-indigo-600 text-white shadow-lg shadow-indigo-600/20' : 'text-slate-400 hover:text-white hover:bg-white/5'}`}>
      {icon} <span>{label}</span>
    </button>
  );
}

function CaseManagement({ cases, db, appId, onPrint }) {
  const [view, setView] = useState('list');
  const [formData, setFormData] = useState({
    division: '- Select -',
    category: '- Select -',
    caseType: '- Select -',
    caseNumber: '',
    year: '2026',
    petitioner: '',
    respondent: '',
    previousCase: '',
    bench: '',
    nextDate: '',
    status: 'Running',
    totalBill: 0,
    advancePaid: 0
  });

  const saveCase = async (e) => {
    e.preventDefault();
    await addDoc(collection(db, 'artifacts', appId, 'public', 'data', 'cases'), {
      ...formData,
      createdAt: serverTimestamp()
    });
    setView('list');
  };

  const currentCategories = HIERARCHY[formData.division]?.categories || [];
  const currentTypes = HIERARCHY[formData.division]?.typeMapping?.[formData.category] || [];

  return (
    <div className="space-y-8">
      <div className="flex justify-between items-center">
        <div>
           <h3 className="text-2xl font-black text-slate-800 tracking-tight uppercase">Records Management</h3>
           <p className="text-sm text-slate-500 font-medium">Tracking Supreme Court Cases</p>
        </div>
        <Button onClick={() => setView(view === 'list' ? 'entry' : 'list')}>
          {view === 'list' ? <><Plus size={20}/> Add New Case</> : 'Back to List'}
        </Button>
      </div>

      {view === 'entry' ? (
        <Card className="max-w-4xl mx-auto border-t-8 border-t-indigo-600 shadow-2xl">
          <div className="bg-slate-900 p-8 text-center text-white">
             <h4 className="text-xl font-black uppercase tracking-widest">Supreme Court Entry Form</h4>
          </div>
          
          <form onSubmit={saveCase} className="p-10 space-y-8 bg-white">
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <FormInput label="Division" type="select" options={DIVISIONS} value={formData.division} onChange={v => setFormData({...formData, division: v, category: '- Select -'})} />
              <FormInput label="Category" type="select" options={currentCategories} value={formData.category} onChange={v => setFormData({...formData, category: v})} />
              <FormInput label="Case Type" type="select" options={currentTypes} value={formData.caseType} onChange={v => setFormData({...formData, caseType: v})} />
            </div>
            <div className="grid grid-cols-2 md:grid-cols-4 gap-6">
              <FormInput label="Number" placeholder="000" value={formData.caseNumber} onChange={v => setFormData({...formData, caseNumber: v})} />
              <FormInput label="Year" value={formData.year} onChange={v => setFormData({...formData, year: v})} />
              <div className="col-span-2">
                <FormInput label="Petitioner" value={formData.petitioner} onChange={v => setFormData({...formData, petitioner: v})} />
              </div>
            </div>
            <div className="flex justify-end pt-4">
              <Button type="submit" className="px-10">Save Record</Button>
            </div>
          </form>
        </Card>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {cases.map(c => (
            <Card key={c.id} className="p-6 hover:shadow-lg transition-all border-l-4 border-l-indigo-500">
              <div className="flex justify-between items-start mb-4">
                <div className="text-[10px] font-black text-indigo-600 uppercase bg-indigo-50 px-2 py-1 rounded">{c.caseType}</div>
                <div className="text-xs font-black text-slate-900">{c.caseNumber}/{c.year}</div>
              </div>
              <p className="text-sm font-bold text-slate-800 mb-4 truncate uppercase">{c.petitioner || 'No Petitioner'}</p>
              <div className="flex justify-between items-center border-t pt-4">
                 <button onClick={() => onPrint(c)} className="text-[10px] font-black text-indigo-600 flex items-center gap-1 uppercase">
                   <Printer size={14}/> Print Invoice
                 </button>
                 <span className="text-[9px] font-bold text-slate-400 uppercase">{c.status}</span>
              </div>
            </Card>
          ))}
        </div>
      )}
    </div>
  );
}

function FormInput({ label, type = 'text', options = [], placeholder, value, onChange }) {
  return (
    <div className="space-y-1">
      <label className="text-[10px] font-black text-slate-400 uppercase tracking-wider">{label}</label>
      {type === 'select' ? (
        <div className="relative">
          <select className="w-full appearance-none bg-slate-50 border border-slate-200 rounded-xl px-4 py-2.5 text-sm font-bold text-slate-800 outline-none focus:border-indigo-600" value={value} onChange={e => onChange(e.target.value)}>
            <option>- Select -</option>
            {options.map(o => <option key={o} value={o}>{o}</option>)}
          </select>
          <ChevronDown className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-400" size={14} />
        </div>
      ) : (
        <input type={type} className="w-full bg-slate-50 border border-slate-200 rounded-xl px-4 py-2.5 text-sm font-bold text-slate-800 outline-none focus:border-indigo-600" placeholder={placeholder} value={value} onChange={e => onChange(e.target.value)} />
      )}
    </div>
  );
}

function Dashboard({ cases, clients, onPrint }) {
  return (
    <div className="space-y-10">
      <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <StatCard label="Total Cases" val={cases.length} icon={<Scale size={20}/>} color="bg-indigo-600" />
        <StatCard label="Client Base" val={clients.length} icon={<Users size={20}/>} color="bg-emerald-500" />
        <StatCard label="Finance Overview" val={`৳ ${cases.reduce((acc, c) => acc + (parseFloat(c.totalBill || 0) - parseFloat(c.advancePaid || 0)), 0).toLocaleString()}`} icon={<Receipt size={20}/>} color="bg-rose-500" />
      </div>
      <Card className="p-8">
        <h3 className="text-sm font-black uppercase mb-6 tracking-widest text-slate-800 flex items-center gap-2">
          <Calendar size={18} className="text-indigo-600"/> Recent Cases
        </h3>
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          {cases.slice(-4).map(c => (
            <div key={c.id} className="p-4 bg-slate-50 rounded-xl border border-slate-100 flex justify-between items-center">
              <div>
                <div className="text-[10px] font-black text-slate-900">{c.caseNumber}/{c.year}</div>
                <div className="text-[8px] font-bold text-slate-400 uppercase">{c.caseType}</div>
              </div>
              <button onClick={() => onPrint(c)} className="p-1.5 text-indigo-600 hover:bg-white rounded-lg transition-all shadow-sm">
                <Printer size={14}/>
              </button>
            </div>
          ))}
        </div>
      </Card>
    </div>
  );
}

function StatCard({ label, val, icon, color }) {
  return (
    <Card className="p-6 flex items-center gap-5">
      <div className={`${color} p-4 rounded-2xl text-white`}>{icon}</div>
      <div>
        <h4 className="text-2xl font-black text-slate-800 tracking-tighter">{val}</h4>
        <p className="text-[9px] font-black text-slate-400 uppercase tracking-widest">{label}</p>
      </div>
    </Card>
  );
}

function AIAssistant() {
  const [p, setP] = useState('');
  const [msg, setMsg] = useState([{ r: 'ai', t: 'Legal AI ready. Ask about Supreme Court rules or drafting guidelines.' }]);
  const ask = () => { if(!p) return; setMsg([...msg, { r: 'u', t: p }]); setP(''); setTimeout(() => setMsg(prev => [...prev, { r: 'ai', t: "Case laws and precedents are vital. Reference the DLR or Supreme Court Reports for stronger arguments." }]), 1000); };
  return (
    <Card className="h-[60vh] flex flex-col border-none shadow-xl overflow-hidden">
      <div className="bg-slate-900 p-5 flex items-center gap-3"><Sparkles size={16} className="text-indigo-400" /><h4 className="text-white font-black uppercase text-xs tracking-widest">Intelligence Portal</h4></div>
      <div className="flex-1 overflow-y-auto p-6 space-y-4 bg-slate-50">{msg.map((m, i) => (<div key={i} className={`flex ${m.r === 'u' ? 'justify-end' : 'justify-start'}`}><div className={`p-3.5 rounded-2xl text-xs font-bold ${m.r === 'u' ? 'bg-indigo-600 text-white' : 'bg-white text-slate-700 border shadow-sm'}`}>{m.t}</div></div>))}</div>
      <div className="p-4 bg-white border-t flex gap-3"><input className="flex-1 p-3 bg-slate-50 border rounded-xl outline-none focus:border-indigo-600 font-bold text-xs" placeholder="Ask AI..." value={p} onChange={e => setP(e.target.value)} onKeyPress={e => e.key === 'Enter' && ask()} /><Button onClick={ask} className="px-5"><ArrowRight size={16}/></Button></div>
    </Card>
  );
}

function ClientRegistry({ clients, db, appId }) {
  const [f, setF] = useState({ name: '', phone: '' });
  const save = async () => { if(!f.name) return; await addDoc(collection(db, 'artifacts', appId, 'public', 'data', 'clients'), { ...f, createdAt: serverTimestamp() }); setF({ name: '', phone: '' }); };
  return (
    <div className="space-y-6">
      <Card className="p-6 border-t-4 border-t-emerald-500">
        <h3 className="font-black uppercase mb-4 text-xs tracking-widest text-slate-800">Register New Client</h3>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 items-end">
          <FormInput label="Name" value={f.name} onChange={v => setF({...f, name: v})} />
          <FormInput label="Phone" value={f.phone} onChange={v => setF({...f, phone: v})} />
          <Button onClick={save} variant="success" className="h-[38px] text-[10px] uppercase font-black">Add Record</Button>
        </div>
      </Card>
      <Card className="p-0 overflow-hidden"><table className="w-full text-left"><thead className="bg-slate-900 text-white text-[9px] uppercase font-black"><tr><th className="p-4">Name</th><th className="p-4">Contact</th><th className="p-4 text-right">Action</th></tr></thead><tbody className="divide-y">{clients.map(c => (<tr key={c.id} className="text-xs font-bold"><td className="p-4 uppercase">{c.name}</td><td className="p-4 text-slate-500">{c.phone}</td><td className="p-4 text-right"><button className="text-indigo-600 hover:underline">Profile</button></td></tr>))}</tbody></table></Card>
    </div>
  );
}

function SettingsPanel({ settings, setSettings }) {
  const [temp, setTemp] = useState(settings);
  return (
    <Card className="max-w-md mx-auto p-10 space-y-5 shadow-xl border-t-4 border-t-slate-800">
      <h3 className="font-black uppercase tracking-widest text-slate-800 text-center mb-6">Chamber Profile</h3>
      <FormInput label="Chamber Name" value={temp.chamberName} onChange={v => setTemp({...temp, chamberName: v})} />
      <FormInput label="Address" value={temp.address} onChange={v => setTemp({...temp, address: v})} />
      <FormInput label="Phone" value={temp.phone} onChange={v => setTemp({...temp, phone: v})} />
      <div className="grid grid-cols-2 gap-4"><FormInput label="Admin User" value={temp.adminUser} onChange={v => setTemp({...temp, adminUser: v})} /><FormInput label="Admin Pass" type="password" value={temp.adminPass} onChange={v => setTemp({...temp, adminPass: v})} /></div>
      <Button onClick={() => setSettings(temp)} className="w-full py-3 font-black uppercase text-xs">Update Profile</Button>
    </Card>
  );
}
