package com.example.festnav;

import android.content.Intent;
import android.os.Bundle;
import android.view.View;
import android.widget.Toast;
import androidx.appcompat.app.AppCompatActivity;

public class DetailEvent extends AppCompatActivity {

    private View btnKembaliDetail, btnBukaMap1, btnBukaMap2;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_detail_event);

        // Menghubungkan variabel dengan ID di XML
        btnKembaliDetail = findViewById(R.id.btnKembaliDetail);
        btnBukaMap1 = findViewById(R.id.btnBukaMap1);
        btnBukaMap2 = findViewById(R.id.btnBukaMap2);

        // 1. Tombol Panah Kembali (<) diklik -> Kembali ke halaman sebelumnya (Dashboard)
        if (btnKembaliDetail != null) {
            btnKembaliDetail.setOnClickListener(v -> finish());
        }

        // 2. Tombol "Buka Map" Hari 1 diklik -> Buka PetaDinamis Mode Outdoor
        if (btnBukaMap1 != null) {
            btnBukaMap1.setOnClickListener(v -> {
                Toast.makeText(this, "Membuka Peta Outdoor Day 1", Toast.LENGTH_SHORT).show();
                bukaPeta("OUTDOOR", "Day 1: Lapangan Outdoor Festival");
            });
        }

        // 3. Tombol "Buka Map" Hari 2 diklik -> Buka PetaDinamis Mode Indoor
        if (btnBukaMap2 != null) {
            btnBukaMap2.setOnClickListener(v -> {
                Toast.makeText(this, "Membuka Peta Indoor Day 2", Toast.LENGTH_SHORT).show();
                bukaPeta("INDOOR", "Day 2: Gedung Indoor Pameran");
            });
        }
    }

    private void bukaPeta(String modePeta, String namaLokasi) {
        Intent intent = new Intent(DetailEvent.this, PetaDinamis.class);
        intent.putExtra("MODE_PETA", modePeta);
        intent.putExtra("NAMA_LOKASI", namaLokasi);
        startActivity(intent);
    }
}