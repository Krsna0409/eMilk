package com.emilk.controller;

import com.emilk.dao.CustomerDAO;
import com.emilk.dao.MachineDAO;
import com.emilk.model.Machine;
import com.emilk.model.User;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import java.sql.Date;

/**
 * MachineController — handles /machines CRUD.
 */
@Controller
@RequestMapping("/machines")
public class MachineController {

    @Autowired private MachineDAO  machineDAO;
    @Autowired private CustomerDAO customerDAO;

    @GetMapping
    public String list(Model model, HttpSession session) {
        User u = (User) session.getAttribute("loggedInUser");
        if (u == null) return "redirect:/login";

        if ("IDMC_ADMIN".equals(u.getRole())) {
            model.addAttribute("machines", machineDAO.findAll());
        } else {
            model.addAttribute("machines", machineDAO.findByCustomer(u.getCustomerId()));
        }
        model.addAttribute("customers", customerDAO.findAll());
        model.addAttribute("currentPage", "machines");
        return "machines";
    }

    @PostMapping("/save")
    public String save(@ModelAttribute Machine machine,
                       @RequestParam(value = "installedOnStr", required = false) String installedOnStr,
                       HttpSession session,
                       RedirectAttributes ra) {
        User u = (User) session.getAttribute("loggedInUser");
        if (u == null) return "redirect:/login";

        try {
            if (installedOnStr != null && !installedOnStr.isEmpty()) {
                machine.setInstalledOn(Date.valueOf(installedOnStr));
            }
            if (machine.getId() == 0) {
                machineDAO.save(machine);
                ra.addFlashAttribute("successMsg", "Machine added successfully.");
            } else {
                machineDAO.update(machine);
                ra.addFlashAttribute("successMsg", "Machine updated successfully.");
            }
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", "Error: " + e.getMessage());
        }
        return "redirect:/machines";
    }

    @GetMapping("/edit/{id}")
    @ResponseBody
    public Machine edit(@PathVariable int id) {
        return machineDAO.findById(id);
    }

    @PostMapping("/delete/{id}")
    public String delete(@PathVariable int id, RedirectAttributes ra) {
        machineDAO.delete(id);
        ra.addFlashAttribute("successMsg", "Machine deleted.");
        return "redirect:/machines";
    }
}
