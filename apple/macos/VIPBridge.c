#include "VIPBridge.h"
#include <Python.h>
#include <stdio.h>
#include <string.h>
static PyObject *panel;
static char error[1024], state[8192];
const char *hb_error(void) { return error; }
static int fail(const char *fallback) {
    snprintf(error,sizeof error,"%s",fallback);
    if(PyErr_Occurred()) {
        PyObject *ex=PyErr_GetRaisedException();
        PyObject *s=ex?PyObject_Str(ex):NULL;
        const char *t=s?PyUnicode_AsUTF8(s):NULL;
        if(t) snprintf(error,sizeof error,"%s",t);
        Py_XDECREF(s); Py_XDECREF(ex); PyErr_Clear();
    }
    return 0;
}
static int done(PyObject *r) { if(!r) return fail("Emulator call failed"); Py_DECREF(r); error[0]=0; return 1; }
int hb_init(const char *resources) {
    if(panel) return 1;
    PyConfig c; PyConfig_InitIsolatedConfig(&c);
    c.site_import=0; c.write_bytecode=0; c.module_search_paths_set=1;
    char path[4096];
    const char *subpaths[]={"python","../Frameworks/python-modules","engine"};
    for(int i=0;i<3;i++){
        if(snprintf(path,sizeof path,"%s/%s",resources,subpaths[i]) >= sizeof path) { PyConfig_Clear(&c); return fail("Resource path too long"); }
        wchar_t *w=Py_DecodeLocale(path,NULL);
        if(!w){PyConfig_Clear(&c);return 0;}
        PyStatus s=PyWideStringList_Append(&c.module_search_paths,w);
        PyMem_RawFree(w);
        if(PyStatus_Exception(s)){PyConfig_Clear(&c);return fail("Python path configuration failed");}
    }
    PyStatus s=Py_InitializeFromConfig(&c); PyConfig_Clear(&c);
    if(PyStatus_Exception(s)){snprintf(error,sizeof error,"%s",s.err_msg?s.err_msg:"Python initialization failed"); return 0;}
    PyObject *m=PyImport_ImportModule("frontpanel");
    if(!m)return fail("Cannot import frontpanel");
    PyObject *klass=PyObject_GetAttrString(m,"FrontPanel"); Py_DECREF(m);
    if(!klass)return fail("Cannot load FrontPanel");
    panel=PyObject_CallNoArgs(klass); Py_DECREF(klass);
    if(!panel)return fail("Cannot initialize VIP");
    return done(PyObject_CallMethod(panel,"load_sample",NULL));
}
int hb_command(const char *name){if(!panel)return 0;return done(PyObject_CallMethod(panel,"command","s",name));}
int hb_key(int key,int down){if(!panel)return 0;return done(PyObject_CallMethod(panel,"key","ii",key,down));}
int hb_rom(const uint8_t *data,size_t size,const char *name){
    if(!panel||size<2||size>3584)return fail("ROM must contain 2–3584 bytes");
    PyObject *b=PyBytes_FromStringAndSize((const char *)data,(Py_ssize_t)size);
    if(!b)return fail("Cannot copy ROM");
    PyObject *r=PyObject_CallMethod(panel,"load_rom","Os",b,name);Py_DECREF(b);return done(r);
}
int hb_frame(uint8_t *pixels,size_t size){
    if(!panel||size!=2048)return 0;PyObject *b=PyObject_CallMethod(panel,"frame",NULL);
    if(!b)return fail("Cannot read screen");
    if(!PyBytes_Check(b)||PyBytes_GET_SIZE(b)!=2048){Py_DECREF(b);return fail("Unexpected framebuffer dimensions");}
    memcpy(pixels,PyBytes_AS_STRING(b),2048);Py_DECREF(b);return 1;
}
const char *hb_state(void){
    if(!panel)return NULL;PyObject *r=PyObject_CallMethod(panel,"state_json",NULL);
    if(!r){fail("Cannot read state");return NULL;}
    const char *s=PyUnicode_AsUTF8(r);
    if(!s||strlen(s)>=sizeof state){Py_DECREF(r);fail("Invalid state");return NULL;}
    strcpy(state,s);Py_DECREF(r);return state;
}

int hb_demo(const char *name) {
    if(!panel) return 0;
    return done(PyObject_CallMethod(panel,"load_demo","s",name));
}
const char *hb_memory(int address) {
    if(!panel) return NULL;
    PyObject *s=PyObject_CallMethod(panel,"memory","i",address);
    if(!s){fail("Cannot read memory");return NULL;}
    const char *v=PyUnicode_AsUTF8(s);
    if(!v||strlen(v)>=sizeof state){Py_DECREF(s);fail("Invalid memory format");return NULL;}
    strcpy(state,v);Py_DECREF(s);return state;
}
