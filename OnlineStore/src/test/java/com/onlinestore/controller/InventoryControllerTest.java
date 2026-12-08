package com.onlinestore.controller;


import com.onlinestore.dao.InventoryDAO;
import com.onlinestore.dao.ProductDAO;

import com.onlinestore.model.Inventory;
import com.onlinestore.model.Product;
import com.onlinestore.model.User;

import com.onlinestore.model.enums.Role;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import org.mockito.MockedConstruction;

import java.util.List;

import static org.mockito.Mockito.*;


public class InventoryControllerTest {

    private HttpServletRequest request;
    private HttpServletResponse response;
    private HttpSession session;
    private RequestDispatcher dispatcher;


    // ==========================================
    // SETUP
    // ==========================================
// Run this method before each test.
@BeforeEach
void setUp() {

    // Create a mock HTTP request to simulate client requests.
    request = mock(HttpServletRequest.class);

    // Create a mock HTTP response to verify server responses.
    response = mock(HttpServletResponse.class);

    // Create a mock session to simulate logged-in users.
    session = mock(HttpSession.class);

    // Create a mock dispatcher to verify forwarding to JSP pages.
    dispatcher = mock(RequestDispatcher.class);
}


    // ==========================================
    // TEST 1: CUSTOMER CANNOT ACCESS INVENTORY
    // ==========================================

    @Test
    void testCustomerCannotAccessInventory() throws Exception {

        // Arrange

        InventoryController controller =
                new InventoryController();

        User customer = new User();

        customer.setId(10);
        customer.setRole(Role.CUSTOMER);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(customer);

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendError(403, "Access denied.");
        
    }


    // ==========================================
    // TEST 2: INVENTORY WITHOUT LOGIN
    // ==========================================

    @Test
    void testInventoryWithoutLogin() throws Exception {

        // Arrange

        InventoryController controller =
                new InventoryController();

        when(request.getSession(false))
                .thenReturn(null);

        // Act

        controller.doGet(request, response);

        // Assert
verify(response).sendError(403, "Access denied.");
        
    }


    // ==========================================
    // TEST 3: DELIVERY CANNOT ACCESS INVENTORY
    // ==========================================

    @Test
    void testDeliveryCannotAccessInventory() throws Exception {

        // Arrange

        InventoryController controller =
                new InventoryController();

        User deliveryUser = new User();

        deliveryUser.setId(20);
        deliveryUser.setRole(Role.DELIVERY);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(deliveryUser);

        // Act

        controller.doGet(request, response);

        // Assert

        verify(response).sendError(403, "Access denied.");
    }


    // ==========================================
    // TEST 4: ADMIN CAN VIEW EMPTY INVENTORY
    // ==========================================

    @Test
    void testAdminCanViewEmptyInventory() throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getRequestDispatcher(
                "/views/admin/inventory-management.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(List.of());
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(List.of());
                            }
                    )
        ) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "totalInventoryProducts",
                    0
            );

            verify(request).setAttribute(
                    "lowStockCount",
                    0
            );

            verify(request).setAttribute(
                    "outOfStockCount",
                    0
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }


    // ==========================================
    // TEST 5: MANAGER CAN VIEW INVENTORY STATISTICS
    // ==========================================

    @Test
    void testManagerCanViewInventoryStatistics()
            throws Exception {

        // Arrange

        User manager = new User();

        manager.setId(15);
        manager.setRole(Role.MANAGER);

        Inventory item1 = new Inventory();

        item1.setProductId(101);
        item1.setQuantity(0);

        Inventory item2 = new Inventory();

        item2.setProductId(102);
        item2.setQuantity(3);

        Inventory item3 = new Inventory();

        item3.setProductId(103);
        item3.setQuantity(20);

        List<Inventory> items =
                List.of(item1, item2, item3);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(manager);

        when(request.getRequestDispatcher(
                "/views/admin/inventory-management.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(items);
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(List.of());
                            }
                    )
        ) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "totalInventoryProducts",
                    3
            );

            verify(request).setAttribute(
                    "lowStockCount",
                    1
            );

            verify(request).setAttribute(
                    "outOfStockCount",
                    1
            );

            verify(request).setAttribute(
                    "inventoryItems",
                    items
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }


    // ==========================================
    // TEST 6: SEARCH INVENTORY BY PRODUCT NAME
    // ==========================================

    @Test
    void testSearchInventoryByProductName()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        Product laptop = new Product();

        laptop.setId(101);
        laptop.setName("Gaming Laptop");

        Product mouse = new Product();

        mouse.setId(102);
        mouse.setName("Wireless Mouse");

        Inventory laptopInventory = new Inventory();

        laptopInventory.setProductId(101);
        laptopInventory.setQuantity(10);

        Inventory mouseInventory = new Inventory();

        mouseInventory.setProductId(102);
        mouseInventory.setQuantity(20);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("search"))
                .thenReturn("laptop");

        when(request.getRequestDispatcher(
                "/views/admin/inventory-management.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(
                                                List.of(
                                                        laptopInventory,
                                                        mouseInventory
                                                )
                                        );
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(
                                                List.of(laptop, mouse)
                                        );
                            }
                    )
        ) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "inventoryItems",
                    List.of(laptopInventory)
            );

            verify(request).setAttribute(
                    "totalInventoryProducts",
                    2
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }


    // ==========================================
    // TEST 7: SEARCH INVENTORY BY PRODUCT ID
    // ==========================================

    @Test
    void testSearchInventoryByProductId()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        Inventory item1 = new Inventory();

        item1.setProductId(101);
        item1.setQuantity(10);

        Inventory item2 = new Inventory();

        item2.setProductId(102);
        item2.setQuantity(20);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("search"))
                .thenReturn("102");

        when(request.getRequestDispatcher(
                "/views/admin/inventory-management.jsp"
        )).thenReturn(dispatcher);

        try (
            MockedConstruction<InventoryDAO> mockedInventory =
                    mockConstruction(
                            InventoryDAO.class,
                            (mock, context) -> {

                                when(mock.findAll())
                                        .thenReturn(
                                                List.of(item1, item2)
                                        );
                            }
                    );

            MockedConstruction<ProductDAO> mockedProducts =
                    mockConstruction(
                            ProductDAO.class,
                            (mock, context) -> {

                                when(mock.findAllIncludingInactive())
                                        .thenReturn(List.of());
                            }
                    )
        ) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doGet(request, response);

            // Assert

            verify(request).setAttribute(
                    "inventoryItems",
                    List.of(item2)
            );

            verify(dispatcher).forward(
                    request,
                    response
            );
        }
    }


    // ==========================================
    // TEST 8: INVALID INVENTORY ACTION
    // ==========================================

    @Test
    void testInvalidInventoryAction() throws Exception {

        // Arrange

        InventoryController controller =
                new InventoryController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("duplicateInventory");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/inventory"
                + "?error=Invalid+inventory+action."
        );
    }


    // ==========================================
    // TEST 9: INVALID PRODUCT ID
    // ==========================================

    @Test
    void testUpdateInventoryWithInvalidProductId()
            throws Exception {

        // Arrange

        InventoryController controller =
                new InventoryController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("updateQuantity");

        when(request.getParameter("productId"))
                .thenReturn("-5");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/inventory"
                + "?error=Invalid+Product+ID."
        );
    }


    // ==========================================
    // TEST 10: NEGATIVE INVENTORY QUANTITY
    // ==========================================

    @Test
    void testUpdateInventoryWithNegativeQuantity()
            throws Exception {

        // Arrange

        InventoryController controller =
                new InventoryController();

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("updateQuantity");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("-10");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        // Act

        controller.doPost(request, response);

        // Assert

        verify(response).sendRedirect(
                "/OnlineStore/admin/inventory"
                + "?error=Invalid+Quantity."
        );
    }


    // ==========================================
    // TEST 11: INVENTORY RECORD NOT FOUND
    // ==========================================

    @Test
    void testUpdateInventoryRecordNotFound()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("updateQuantity");

        when(request.getParameter("productId"))
                .thenReturn("9999");

        when(request.getParameter("quantity"))
                .thenReturn("10");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<InventoryDAO> mockedInventory =
                     mockConstruction(
                             InventoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findByProductId(9999))
                                         .thenReturn(null);
                             }
                     )) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(response).sendRedirect(
                    "/OnlineStore/admin/inventory"
                    + "?error=Inventory+record+not+found."
            );

            verify(
                    mockedInventory.constructed().get(0),
                    never()
            ).updateQuantity(anyInt(), anyInt());
        }
    }


    // ==========================================
    // TEST 12: UPDATE INVENTORY SUCCESSFULLY
    // ==========================================

    @Test
    void testUpdateInventorySuccessfully()
            throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        Inventory inventory = new Inventory();

        inventory.setProductId(15);
        inventory.setQuantity(5);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("updateQuantity");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("20");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<InventoryDAO> mockedInventory =
                     mockConstruction(
                             InventoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findByProductId(15))
                                         .thenReturn(inventory);

                                 when(mock.updateQuantity(15, 20))
                                         .thenReturn(true);
                             }
                     )) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedInventory.constructed().get(0)
            ).updateQuantity(15, 20);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/inventory"
                    + "?message=Inventory+quantity+updated+successfully."
            );
        }
    }


    // ==========================================
    // TEST 13: UPDATE INVENTORY TO ZERO
    // ==========================================

    @Test
    void testUpdateInventoryToZero() throws Exception {

        // Arrange

        User manager = new User();

        manager.setId(20);
        manager.setRole(Role.MANAGER);

        Inventory inventory = new Inventory();

        inventory.setProductId(15);
        inventory.setQuantity(10);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(manager);

        when(request.getParameter("action"))
                .thenReturn("updateQuantity");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("0");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<InventoryDAO> mockedInventory =
                     mockConstruction(
                             InventoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findByProductId(15))
                                         .thenReturn(inventory);

                                 when(mock.updateQuantity(15, 0))
                                         .thenReturn(true);
                             }
                     )) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedInventory.constructed().get(0)
            ).updateQuantity(15, 0);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/inventory"
                    + "?message=Inventory+quantity+updated+successfully."
            );
        }
    }


    // ==========================================
    // TEST 14: INVENTORY UPDATE FAILS
    // ==========================================

    @Test
    void testUpdateInventoryFails() throws Exception {

        // Arrange

        User admin = new User();

        admin.setId(10);
        admin.setRole(Role.ADMIN);

        Inventory inventory = new Inventory();

        inventory.setProductId(15);
        inventory.setQuantity(5);

        when(request.getSession(false))
                .thenReturn(session);

        when(session.getAttribute("loggedInUser"))
                .thenReturn(admin);

        when(request.getParameter("action"))
                .thenReturn("updateQuantity");

        when(request.getParameter("productId"))
                .thenReturn("15");

        when(request.getParameter("quantity"))
                .thenReturn("20");

        when(request.getContextPath())
                .thenReturn("/OnlineStore");

        try (MockedConstruction<InventoryDAO> mockedInventory =
                     mockConstruction(
                             InventoryDAO.class,
                             (mock, context) -> {

                                 when(mock.findByProductId(15))
                                         .thenReturn(inventory);

                                 when(mock.updateQuantity(15, 20))
                                         .thenReturn(false);
                             }
                     )) {

            InventoryController controller =
                    new InventoryController();

            controller.init();

            // Act

            controller.doPost(request, response);

            // Assert

            verify(
                    mockedInventory.constructed().get(0)
            ).updateQuantity(15, 20);

            verify(response).sendRedirect(
                    "/OnlineStore/admin/inventory"
                    + "?error=Unable+to+update+inventory+quantity."
            );
        }
    }
}