import java.io.*; import java.util.*; import java.util.zip.*;
import org.objectweb.asm.*;

/** tor-android calls FileObserver(File) (API 29). Android 6 only has FileObserver(String).
 *  Usage: PatchTorFileObserver in.aar out.aar */
public class PatchTorFileObserver {
  static int patched = 0;
  static byte[] all(InputStream in) throws IOException { return in.readAllBytes(); }
  static byte[] zip(byte[] src, boolean outer) throws IOException {
    ByteArrayOutputStream bo = new ByteArrayOutputStream();
    try (ZipInputStream in = new ZipInputStream(new ByteArrayInputStream(src)); ZipOutputStream out = new ZipOutputStream(bo)) {
      for (ZipEntry e; (e = in.getNextEntry()) != null; ) {
        byte[] d = all(in);
        if (outer && e.getName().equals("classes.jar")) d = zip(d, false);
        else if (!outer && e.getName().endsWith(".class")) d = cls(d);
        ZipEntry n = new ZipEntry(e.getName()); n.setTime(e.getTime());
        out.putNextEntry(n); out.write(d); out.closeEntry();
      }
    }
    return bo.toByteArray();
  }
  static byte[] cls(byte[] d) {
    ClassReader r = new ClassReader(d); ClassWriter w = new ClassWriter(0); int before = patched;
    r.accept(new ClassVisitor(Opcodes.ASM9, w) {
      @Override public MethodVisitor visitMethod(int a, String n, String s, String g, String[] x) {
        return new MethodVisitor(Opcodes.ASM9, super.visitMethod(a, n, s, g, x)) {
          @Override public void visitMethodInsn(int op, String o, String m, String desc, boolean itf) {
            if (o.equals("android/os/FileObserver") && m.equals("<init>") && desc.contains("Ljava/io/File;")) {
              if (!desc.equals("(Ljava/io/File;)V")) throw new IllegalStateException("chua ho tro " + desc);
              super.visitMethodInsn(Opcodes.INVOKEVIRTUAL, "java/io/File", "getAbsolutePath", "()Ljava/lang/String;", false);
              desc = "(Ljava/lang/String;)V"; patched++;
            }
            super.visitMethodInsn(op, o, m, desc, itf);
          }
        };
      }
    }, 0);
    return patched == before ? d : w.toByteArray();
  }
  public static void main(String[] a) throws Exception {
    byte[] in; try (InputStream f = new FileInputStream(a[0])) { in = all(f); }
    byte[] out = zip(in, true);
    if (patched == 0) throw new IllegalStateException("khong thay FileObserver(File)");
    try (OutputStream f = new FileOutputStream(a[1])) { f.write(out); }
    System.out.println("da va " + patched + " cho");
  }
}
