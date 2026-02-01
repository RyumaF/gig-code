package com.github.RyumaF.gigcode.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import com.github.RyumaF.gigcode.entity.User;

@Repository
public interface UserRepository extends JpaRepository<User,Long>{
    List<User> findAllByOrderByCreatedAtAsc();
}
