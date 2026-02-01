package com.github.RyumaF.gigcode.entity;

import java.time.LocalDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "users")
public class User {
    @Id
    @GeneratedValue
    private Long id;

    @Column(name = "name", nullable = false, length = 100)
    private String name;

    @Column(name = "age", nullable = false)
    private Integer age;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    // デフォルトコンストラクタ
    public User() {
    }

    // 登録用コンストラクタ
    public User(String name, Integer age, LocalDateTime createdAt) {
        this.name = name;
        this.age = age;
        this.createdAt = createdAt;
    }

    // 読み取り用のコンストラクタ
    public User(Long id, String name, Integer age, LocalDateTime createdAt) {
        this.id = id;
        this.name = name;
        this.age = age;
        this.createdAt = createdAt;
    }

    public Long getId() {
        return this.id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getName() {
        return this.name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public Integer getAge() {
        return age;
    }

    public void setAge(Integer age) {
        this.age = age;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
}
