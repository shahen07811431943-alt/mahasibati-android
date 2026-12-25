package com.example.mahasabati;

import android.app.Activity;
import android.os.Bundle;
import android.graphics.Color;
import android.view.Gravity;
import android.view.View;
import android.widget.*;
import org.json.JSONArray;
import org.json.JSONObject;

public class MainActivity extends Activity {
    private final String PREF = "ledger";
    private JSONArray entries = new JSONArray();
    private LinearLayout root, rows;
    private TextView totals;
    private EditText titleInput, amountInput;
    private Spinner typeInput;

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().getDecorView().setLayoutDirection(android.view.View.LAYOUT_DIRECTION_RTL);
        try { entries = new JSONArray(getPreferences(0).getString(PREF, "[]")); } catch (Exception ignored) {}
        root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setPadding(24, 28, 24, 16); root.setBackgroundColor(Color.rgb(248,249,252));
        ScrollView scroll = new ScrollView(this); scroll.addView(root); setContentView(scroll);
        TextView heading = text("محاسبتي", 28, Color.rgb(24,56,94)); heading.setGravity(Gravity.RIGHT); root.addView(heading);
        totals = text("", 18, Color.DKGRAY); totals.setPadding(0,18,0,18); root.addView(totals);
        titleInput = new EditText(this); titleInput.setHint("وصف العملية"); root.addView(titleInput);
        amountInput = new EditText(this); amountInput.setHint("المبلغ"); amountInput.setInputType(8194); root.addView(amountInput);
        typeInput = new Spinner(this); typeInput.setAdapter(new ArrayAdapter<>(this, android.R.layout.simple_spinner_dropdown_item, new String[]{"مصروف", "دخل"})); root.addView(typeInput);
        Button add = new Button(this); add.setText("إضافة العملية"); root.addView(add); add.setOnClickListener(v -> addEntry());
        TextView label = text("سجل العمليات", 20, Color.BLACK); label.setPadding(0,20,0,8); root.addView(label);
        rows = new LinearLayout(this); rows.setOrientation(LinearLayout.VERTICAL); root.addView(rows); render();
    }
    private TextView text(String s, int size, int color) { TextView t = new TextView(this); t.setText(s); t.setTextSize(size); t.setTextColor(color); return t; }
    private void addEntry() {
        String name = titleInput.getText().toString().trim(), raw = amountInput.getText().toString().trim().replace(',', '.');
        if (name.isEmpty()) { titleInput.setError("أدخل وصف العملية"); return; }
        double amount; try { amount = Double.parseDouble(raw); if (amount <= 0) throw new Exception(); } catch (Exception e) { amountInput.setError("أدخل مبلغاً صحيحاً أكبر من صفر"); return; }
        try { JSONObject item = new JSONObject(); item.put("name", name); item.put("amount", amount); item.put("income", typeInput.getSelectedItemPosition() == 1); entries.put(item); getPreferences(0).edit().putString(PREF, entries.toString()).apply(); titleInput.setText(""); amountInput.setText(""); render(); }
        catch (Exception ignored) { Toast.makeText(this,"تعذر حفظ العملية",Toast.LENGTH_SHORT).show(); }
    }
    private void render() {
        if (rows == null) return; rows.removeAllViews(); double income=0, expense=0;
        for (int i=entries.length()-1;i>=0;i--) { JSONObject x=entries.optJSONObject(i); if (x==null) continue; double a=x.optDouble("amount"); boolean in=x.optBoolean("income"); if(in) income+=a; else expense+=a;
            TextView row=text((in?"دخل · ":"مصروف · ")+x.optString("name")+"    "+String.format(java.util.Locale.US,"%.2f",a),16,in?Color.rgb(20,125,75):Color.rgb(165,55,55)); row.setPadding(12,14,12,14); rows.addView(row); View divider=new View(this); divider.setBackgroundColor(Color.LTGRAY); rows.addView(divider,new LinearLayout.LayoutParams(-1,1)); }
        totals.setText("إجمالي الدخل: "+String.format(java.util.Locale.US,"%.2f",income)+"    المصروفات: "+String.format(java.util.Locale.US,"%.2f",expense)+"\nالرصيد: "+String.format(java.util.Locale.US,"%.2f",income-expense));
        if(entries.length()==0) rows.addView(text("لا توجد عمليات بعد",15,Color.GRAY));
    }
}
