package com.github.RyumaF.gigcode.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.github.RyumaF.gigcode.entity.User;
import com.github.RyumaF.gigcode.repository.UserRepository;

@Service
public class UserService {
    @Autowired
    private UserRepository userRepository;


    public List<User> getAllUser(){
        return userRepository.findAllByOrderByCreatedAtAsc();
    }
}
