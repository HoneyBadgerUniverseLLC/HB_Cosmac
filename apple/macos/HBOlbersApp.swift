import SwiftUI
import AppKit
import UniformTypeIdentifiers
import Combine

struct PanelState: Decodable {
    var registers: [Int]
    var v: [Int]; var i: Int; var delay: Int; var sound: Int
    var D: Int; var DF: Int; var Q: Int; var T: Int; var IE: Int; var P: Int; var X: Int
    var cpu_pc: Int; var cpu_instructions: Int; var cpu_clocks: Int; var chip8_pc: Int
    var status: String
}
@MainActor final class Panel: ObservableObject {
    @Published var pixels = [UInt8](repeating: 0,count: 2048)
    @Published var state: PanelState?
    @Published var error = ""
    @Published var title = "Front panel demo"
    var ready = false
    init() {
        if let path = Bundle.main.resourcePath { ready = path.withCString { hb_init($0) != 0 } }
        if !ready { reportError() } else { refresh() }
    }
    func reportError() { if let p=hb_error(){error=String(cString:p)} }
    func refresh() {
        guard ready else { return }
        var next=[UInt8](repeating:0,count:2048)
        if next.withUnsafeMutableBufferPointer({hb_frame($0.baseAddress,$0.count)}) != 0 { if next != pixels { pixels=next } }
        if let p=hb_state(),let d=String(cString:p).data(using:.utf8) { state=try? JSONDecoder().decode(PanelState.self,from:d) }
    }
    func command(_ name:String) {
        guard ready else {return}
        if name.withCString({hb_command($0)}) == 0 {reportError()}
        refresh()
    }
    func key(_ index:Int,_ down:Bool) {guard ready else{return}; _=hb_key(Int32(index),down ? 1:0)}
    func loadDemo(_ name:String, _ display:String) {
        guard ready else {return}
        if name.withCString({hb_demo($0)}) != 0 { title=display; error=""; refresh() } else {reportError()}
    }
    func memory(_ address:String)->String {
        guard ready,let value=Int(address,radix:16), (0...4064).contains(value) else{return "Enter a hex address from 0000 to 0FE0."}
        guard let result=hb_memory(Int32(value)) else{return "Memory unavailable"}
        return String(cString:result)
    }
    func releaseKeys(){for i in 0..<16{key(i,false)}}
    func open(_ url:URL) {
        let scoped=url.startAccessingSecurityScopedResource()
        defer {if scoped {url.stopAccessingSecurityScopedResource()}}
        do {
            let h=try FileHandle(forReadingFrom:url);defer{try? h.close()}
            let bytes=try h.read(upToCount:3585) ?? Data()
            guard (2...3584).contains(bytes.count) else {error="A ROM must contain 2–3584 bytes.";return}
            let ok=bytes.withUnsafeBytes { raw in url.lastPathComponent.withCString { hb_rom(raw.bindMemory(to:UInt8.self).baseAddress,bytes.count,$0) }}
            if ok != 0 {title=url.lastPathComponent;error="";refresh()}else{reportError()}
        }catch{self.error=error.localizedDescription}
    }
}
struct PixelView: View {
    let pixels:[UInt8]
    var body: some View {
        Canvas { ctx,size in
            let scale=floor(min(size.width/64,size.height/32))
            guard scale>=1 else{return}
            let ox=(size.width-64*scale)/2,oy=(size.height-32*scale)/2
            var path=Path()
            for i in pixels.indices where pixels[i] != 0 {
                path.addRect(CGRect(x:ox+CGFloat(i%64)*scale,y:oy+CGFloat(i/64)*scale,width:scale,height:scale))
            }
            ctx.fill(path,with:.color(Color(red:0.80,green:0.94,blue:0.62)))
        }.aspectRatio(2,contentMode:.fit).background(Color(red:0.07,green:0.12,blue:0.12)).accessibilityLabel("64 by 32 pixel display")
    }
}
struct PanelView: View {
    @StateObject var panel=Panel()
    @State var importer=false
    @State var keyMonitor: Any?
    @State var address="0200"
    @State var memoryText=""
    @State var showMonitor=false
    let keyboardMap:[String:Int]=["1":1,"2":2,"3":3,"4":12,"q":4,"w":5,"e":6,"r":13,"a":7,"s":8,"d":9,"f":14,"z":10,"x":0,"c":11,"v":15]
    let timer=Timer.publish(every:1.0/60,on:.main,in:.common).autoconnect()
    let keypad=[1,2,3,12,4,5,6,13,7,8,9,14,10,0,11,15]
    func hex(_ n:Int, _ width:Int=4)->String{String(format:"%0*X",width,n)}
    var body: some View {
        VStack(alignment:.leading,spacing:14){
            HStack{VStack(alignment:.leading){Text("HB Olbers").font(.largeTitle.bold());Text("CDP1802 • CHIP-8 front panel").foregroundStyle(.secondary)};Spacer();Menu("Programs"){
                Button("Front panel demo"){panel.loadDemo("demo","Front panel demo")}
                Button("Bounce"){panel.loadDemo("bounce","Bounce")}
                Button("Countdown"){panel.loadDemo("countdown","Countdown")}
                Button("Collision lab"){panel.loadDemo("collision_lab","Collision lab")}
                Button("Keypad probe"){panel.loadDemo("keypad_probe","Keypad probe")}
            };Button("Open ROM…"){importer=true}}
            HStack(alignment:.top,spacing:20){
                VStack(alignment:.leading,spacing:12){
                    Text(panel.title).font(.headline)
                    PixelView(pixels:panel.pixels).frame(minWidth:384)
                    HStack{Button("Run"){panel.command("run")};Button("Pause"){panel.command("pause")};Button("Step CHIP-8"){panel.command("step")};Button("Reset"){panel.command("reset")};Spacer()}
                    Text(panel.state?.status.capitalized ?? "Unavailable").foregroundStyle(.secondary)
                    if !panel.error.isEmpty{Text(panel.error).foregroundStyle(.red)}
                    DisclosureGroup("Memory monitor",isExpanded:$showMonitor){
                        HStack{TextField("Hex address",text:$address).frame(width:120);Button("Inspect"){memoryText=panel.memory(address)}}
                        Text(memoryText).font(.system(.body,design:.monospaced)).textSelection(.enabled)
                    }
                    Text("Independent VIP-compatible reconstruction • source-built firmware").font(.caption).foregroundStyle(.secondary)
                }
                VStack(alignment:.leading,spacing:12){
                    Text("Hex keypad").font(.headline)
                    Text("1–4 / Q–R / A–F / Z–V").font(.caption).foregroundStyle(.secondary)
                    LazyVGrid(columns:Array(repeating:GridItem(.fixed(48),spacing:8),count:4),spacing:8){
                        ForEach(keypad,id:\.self){ k in
                            Text(hex(k,1)).font(.title3.monospaced()).frame(width:48,height:42)
                                .background(.quaternary,in:RoundedRectangle(cornerRadius:6))
                                .gesture(DragGesture(minimumDistance:0).onChanged{_ in panel.key(k,true)}.onEnded{_ in panel.key(k,false)})
                                .accessibilityLabel("Hex key "+hex(k,1))
                                .accessibilityAddTraits(.isButton)
                        }
                    }
                    Divider()
                    Text("CDP1802 registers").font(.headline)
                    if let s=panel.state{
                        LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],alignment:.leading,spacing:5){
                            ForEach(Array(s.registers.enumerated()),id:\.offset){i,v in Text("R"+hex(i,1)+"  "+hex(v)).font(.system(.body,design:.monospaced))}
                        }
                        Text("D "+hex(s.D,2)+"  DF "+String(s.DF)+"  Q "+String(s.Q)+"\nP "+hex(s.P,1)+"  X "+hex(s.X,1)+"  IE "+String(s.IE)+"\nCPU PC "+hex(s.cpu_pc)+"\nCHIP-8 PC "+hex(s.chip8_pc)+"\nClocks "+String(s.cpu_clocks)).font(.system(.body,design:.monospaced))
                    }
                    if let s=panel.state {
                        DisclosureGroup("CHIP-8 registers"){
                            Text(s.v.enumerated().map{"V"+hex($0.offset,1)+"="+hex($0.element,2)}.joined(separator:" ")).font(.system(.footnote,design:.monospaced))
                            Text("I "+hex(s.i)+"  DT "+hex(s.delay,2)+"  ST "+hex(s.sound,2)).font(.system(.footnote,design:.monospaced))
                        }
                    }
                }.frame(width:250)
            }
            Spacer(minLength:0)
        }.padding(22).frame(minWidth:780,minHeight:680)
        .onReceive(timer){_ in if panel.state?.status=="running"{panel.command("tick")}}
        .onAppear{
            if keyMonitor == nil {
                keyMonitor=NSEvent.addLocalMonitorForEvents(matching:[.keyDown,.keyUp]){event in
                    guard !(NSApp.keyWindow?.firstResponder is NSTextView),
                        event.modifierFlags.intersection([.command,.control,.option]).isEmpty,
                        let key=event.charactersIgnoringModifiers?.lowercased(),let index=keyboardMap[key] else{return event}
                    panel.key(index,event.type == .keyDown)
                    return nil
                }
            }
        }
        .onDisappear{if let m=keyMonitor{NSEvent.removeMonitor(m)};keyMonitor=nil;panel.releaseKeys()}
        .onReceive(NotificationCenter.default.publisher(for:NSApplication.didResignActiveNotification)){_ in panel.releaseKeys()}
        .fileImporter(isPresented:$importer,allowedContentTypes:[UTType(filenameExtension:"ch8") ?? .data]) { result in if case .success(let url)=result{panel.open(url)} }
    }
}
@main struct HBOlbersApp: App {
    init(){
        if CommandLine.arguments.contains("--smoke-test"){
            guard let path=Bundle.main.resourcePath, path.withCString({hb_init($0)}) != 0 else {fputs("Init failed\n",stderr);exit(1)}
            _=hb_command("run")
            for _ in 0..<60{guard hb_command("tick") != 0 else{exit(2)}}
            var frame=[UInt8](repeating:0,count:2048)
            guard frame.withUnsafeMutableBufferPointer({hb_frame($0.baseAddress,$0.count)}) != 0,frame.contains(where:{$0 != 0}),let statePointer=hb_state() else{exit(3)}
            let s=String(cString:statePointer)
            guard hb_command("pause") != 0,hb_key(15,1) != 0,hb_key(15,0) != 0,hb_command("step") != 0,hb_command("reset") != 0,hb_memory(0x200) != nil,hb_memory(-1) == nil else{exit(4)}
            for name in ["bounce","countdown","collision_lab","keypad_probe"] {guard name.withCString({hb_demo($0)}) != 0,hb_command("run") != 0,hb_command("tick") != 0 else{exit(5)}}
            let rom:[UInt8]=[0x60,0x01,0x12,0x00]
            guard rom.withUnsafeBufferPointer({hb_rom($0.baseAddress,$0.count,"Test ROM")}) != 0,hb_command("step") != 0 else{exit(6)}
            print("VIP bridge smoke PASS: \(frame.filter{$0 != 0}.count) lit pixels; \(s)");exit(0)
        }
    }
    var body: some Scene { Window("HB Olbers",id:"main"){PanelView()}.commands { CommandGroup(replacing: .help) { Button("HB Olbers Help") { NSApp.orderFrontStandardAboutPanel(options: [.applicationName: "HB Olbers", .credits: NSAttributedString(string: "Named for Heinrich Wilhelm Olbers, discoverer of Pallas in 1802. An independent CDP1802 and CHIP-8 educational emulator. Choose a bundled program or open a lawfully obtained binary CHIP-8 program. Use Run, Pause, Step or Reset and the hexadecimal keypad. Not affiliated with RCA or its successors. No network access or account required.")]) } } } }
}
